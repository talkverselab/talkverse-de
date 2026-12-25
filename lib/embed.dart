import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'services/usage.dart';
import 'core/display_feature_inset.dart';
import 'core/embed_env.dart';
import 'core/l10n.dart';
import 'core/theme.dart';
import 'data/account.dart';
import 'data/db/app_database.dart';
import 'data/db/seed_loader.dart';
import 'data/entitlement.dart';
import 'data/purchase.dart';
import 'screens/main_screen.dart';
import 'screens/sync_screen.dart';
import 'screens/ui_lang_select_screen.dart';
import 'services/achievement_service.dart';
import 'services/content_sync.dart';
import 'services/ko_reading.dart';
import 'services/learner_prefs.dart';
import 'services/script_sync.dart';

export 'core/embed_env.dart' show embedded;

/// 통합 앱(Talkverse) 연결점 — 2026-11-09 uk 설계(일본어앱·이탈리아어앱 embed.dart 와 같은 구조).
/// 단독 앱 `main()` 도 이 두 함수를 쓴다: `await embedInit(standalone: true)` → `runApp(embedApp())`.
/// 통합 앱: `await embedInit()` → 이 언어 화면을 열 때 `embedApp(onSwitchLanguage: …)`.

late final AppDatabase appDb;
bool _inited = false;

/// 켤 때 할 일의 결과 — null 이면 아직 하는 중(시작 화면), 끝나면 내려받기 화면을 띄울지.
final ValueNotifier<bool?> _startup = ValueNotifier(null);

/// 「다른 언어 배우기」 — 통합 앱이 넘긴 콜백(없으면 메뉴를 안 보인다).
VoidCallback? switchLanguage;

/// 초기화(화면 방향·runApp 제외). 여러 번 불러도 한 번만 한다. 기기 설정만 읽고 바로 돌아온다 —
/// 낱말 채우기·서버 확인은 뒤에서 하고 그동안 [embedApp] 이 시작 화면을 보인다(단독·통합 앱 같음).
Future<void> embedInit({bool standalone = false}) async {
  if (_inited) return;
  _inited = true;
  embedded = !standalone;
  WidgetsFlutterBinding.ensureInitialized();
  appDb = AppDatabase();
  // 준비 단계 하나가 실패해도 시작 화면에서 멈추지 않게 넘긴다(외부 리뷰 12-13)
  Future<void> step(Future<void> Function() f) async {
    try {
      await f();
    } catch (e) {
      debugPrint('embedInit: $e');
    }
  }
  await step(KoReadingPrefs.load);
  await step(LearnerPrefs.load);
  await step(AchievementService.instance.load);
  // Talkverse ID(로그인 선택) + 평생 이용권 — 2026-11-02, 한자 앱과 같은 공용 클라이언트
  Account.load(); // 저장된 로그인 표시 + 뒤에서 토큰 갱신(기다리지 않음)
  Usage.init().ignore(); // 화면 열람 기록(환불 규정의 열람률) — 실패해도 앱에는 영향 없음
  await step(Entitlement.load);
  // 통합 앱이면 결제 스트림은 공용 결제가 넘겨준다(Purchase.onPurchaseUpdates).
  Purchase.ownStream = standalone;
  // 가격표 = ~/talkverse/PRICING.md(사용자 확정 2026-11-09) — 앱 할인가(30%)·앱 정가.
  // 가격은 스토어 값만 쓴다 — 코드에 원화를 두지 않음(PAYWALL_SPEC §3, 2026-11-23)
  Purchase.configure('de', const [
    Plan('lang_de_1m', 1, 3900, listKrw: 5500),
    Plan('lang_de_3m', 3, 9000, listKrw: 12900),
    Plan('lang_de_1y', 12, 19900, listKrw: 28500),
    Plan('lang_de_life', 0, 0),
    Plan('all_1y', 12, 79000, listKrw: 112900, bundle: true),
    Plan('all_life', 0, 0, bundle: true),
  ]);
  // 시간이 걸리는 일은 기다리지 않는다 — 첫 화면을 먼저 그리고 뒤에서(12-25, ko 8c71c99 방식)
  _startupWork().then((sync) => _startup.value = sync);
}

/// 낱말 채우기·서버 원고·번역 묶음·그림 목록을 함께 한다. 하나가 실패하거나 늦어도 앱은 열린다.
/// 돌려주는 값 = 내려받기 화면을 띄울지.
Future<bool> _startupWork() async {
  Future<void> seed() async {
    try {
      await SeedLoader(appDb).seedIfNeeded();
    } catch (e) {
      debugPrint('embedInit: $e');
    }
  }

  // 회화 원고 서버 판 — 켤 때마다 무조건 확인(그림·음성 내려받기와 따로, 일본어앱 빌드 114). startupWait 를 넘으면 뒤에서 마저 받는다.
  // 화면 언어(번역 묶음)는 기기에 있는 것으로 먼저 읽고, 서버 원고가 바뀌었으면 — 늦게 끝났더라도 — 다시 읽는다.
  Future<void> texts() async {
    final script = ScriptSync.instance.refresh();
    try {
      await UiLang.init(); // 기기 안에서만 읽으니 끝까지 기다린다(전에 고른 언어를 모른 채 홈을 열지 않게)
    } catch (e) {
      debugPrint('embedInit: $e');
    }
    try {
      await script.then((changed) => changed ? UiLang.reload() : null).timeout(ScriptSync.startupWait);
    } catch (_) {}
  }

  // 그림(장면 컷·단어 그림) 기기 내려받기: 버전이 다르면 로딩 화면에서 받고 시작(사용자 지시 2026-11-04)
  Future<bool> art() async {
    try {
      final v = WidgetsBinding.instance.platformDispatcher.views.first;
      final wide = v.physicalSize.shortestSide / v.devicePixelRatio >= 600;
      final wait = await ContentSync.instance.startupWait();
      return await ContentSync.instance.init(large: wide).timeout(wait); // 목록을 못 받으면 내려받기 화면 없이 연다
    } catch (_) {
      return false;
    }
  }

  final (_, _, sync) = await (seed(), texts(), art()).wait;
  return sync;
}

/// runApp 에 넘기는 위젯(통합 앱은 이 언어 화면으로). [onSwitchLanguage] 가 있으면 프로필 · 설정에 「다른 언어 배우기」.
/// [onOrientation] = 단독 앱이 화면 방향을 다시 계산할 때(통합 앱은 넘기지 않는다).
Widget embedApp({VoidCallback? onSwitchLanguage, void Function(double shortest)? onOrientation}) {
  switchLanguage = onSwitchLanguage;
  return GermanUniverseApp(startup: _startup, onOrientation: onOrientation);
}

class GermanUniverseApp extends StatelessWidget {
  /// 켤 때 할 일의 결과(null = 하는 중 → 시작 화면, true = 내려받기 화면부터).
  final ValueListenable<bool?> startup;
  final void Function(double shortest)? onOrientation;
  const GermanUniverseApp({super.key, required this.startup, this.onOrientation});

  @override
  Widget build(BuildContext context) {
    // 표시 언어가 바뀌면 key 가 바뀌어 앱 전체가 새로 그려진다 (홈으로 돌아감).
    return ValueListenableBuilder<String>(
      valueListenable: UiLang.notifier,
      builder: (context, lang, _) => MaterialApp(
        key: ValueKey('app-$lang'),
        title: tr('독일어유니버스'),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.light,
        // 아이폰 Dynamic Type·갤럭시 글자 크기 설정이 커도 타일이 깨지지 않게 1.2배까지만
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          if (onOrientation != null) WidgetsBinding.instance.addPostFrameCallback((_) => onOrientation!(mq.size.shortestSide));
          return MediaQuery(
            data: mq.copyWith(textScaler: mq.textScaler.clamp(maxScaleFactor: 1.2)),
            // 두 화면 기기(듀오) 좌우 시스템 여백·가림 — 모든 화면 공통(외부 리뷰 12-13, vi 본보기)
            child: DisplayFeatureInset(child: child ?? const SizedBox.shrink()),
          );
        },
        // 첫 실행 = 내려받기 → 화면 언어 고르기 → 홈(전 언어 통일, 2026-12-08). 두 번째부터는 바로 홈
        home: ValueListenableBuilder<bool?>(
          valueListenable: startup,
          builder: (_, sync, _) => switch (sync) {
            null => const StartScreen(),
            true => const SyncScreen(next: _LangGate(child: MainScreen())),
            false => const _LangGate(child: MainScreen()),
          },
        ),
      ),
    );
  }
}

/// 켤 때 할 일을 하는 동안 바로 보이는 시작 화면. 화면 언어를 아직 읽기 전이라 글자는 배우는 언어 이름(독일어)만.
class StartScreen extends StatelessWidget {
  const StartScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: AppColors.washi,
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Deutsch', style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.sumi)),
            SizedBox(height: 24),
            SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.muted)),
          ]),
        ),
      );
}

/// 화면 언어를 아직 고르지 않았으면 고르기 화면을 먼저 보인다. 고른 뒤에는 프로필 · 설정에서 바꾼다.
class _LangGate extends StatefulWidget {
  final Widget child;
  const _LangGate({required this.child});
  @override
  State<_LangGate> createState() => _LangGateState();
}

class _LangGateState extends State<_LangGate> {
  @override
  Widget build(BuildContext context) =>
      UiLang.chosen ? widget.child : UiLangSelectScreen(onDone: () => mounted ? setState(() {}) : null);
}
