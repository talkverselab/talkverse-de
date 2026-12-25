// 영어 화면 네 곳 확인(uk 12-10 READY/EN_SCREEN_CHECK.md) — 언어감각·문법(어근·접사 대신)·커리큘럼·글자 소리
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/l10n.dart';
import 'package:german_universe/data/db/app_database.dart';
import 'package:german_universe/data/db/seed_loader.dart';
import 'package:german_universe/main.dart';
import 'package:german_universe/screens/alphabet_screen.dart';
import 'package:german_universe/screens/curriculum_screen.dart';
import 'package:german_universe/screens/grammar_lesson_screen.dart';
import 'package:integration_test/integration_test.dart';
import 'package:german_universe/screens/sense_course_screen.dart';
import 'package:german_universe/services/achievement_service.dart';
import 'package:german_universe/services/curriculum_service.dart';
import 'package:german_universe/services/dialogue_service.dart';
import 'package:german_universe/services/ko_reading.dart';
import 'package:german_universe/services/learner_prefs.dart';
import 'package:german_universe/services/script_sync.dart';
import 'package:german_universe/services/de_phonetics.dart';
import 'package:german_universe/widgets/alphabet_sound_sheet.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  var n = 0;
  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 1500);
    n++;
    // ignore: avoid_print
    print('SHOT:${n.toString().padLeft(2, '0')}_${name}_${UiLang.code}');
    await wait(t, 2500);
  }

  NavigatorState nav(WidgetTester t) => t.state<NavigatorState>(find.byType(Navigator).first);

  Future<void> scroll(WidgetTester t, double dy) async {
    final sc = find.byType(Scrollable);
    if (sc.evaluate().isEmpty) return;
    await t.drag(sc.last, Offset(0, -dy));
    await wait(t, 900);
  }

  /// 열고 찍고, 아래로 내려 한 장 더 찍고 닫는다
  Future<void> open(WidgetTester t, String name, Widget Function() page, {double down = 0, int ms = 3000}) async {
    nav(t).push(MaterialPageRoute<void>(builder: (_) => page()));
    await wait(t, ms);
    await shot(t, name);
    if (down > 0) {
      await scroll(t, down);
      await shot(t, '${name}_down');
    }
    nav(t).pop();
    await wait(t, 800);
  }

  testWidgets('en check shots', timeout: const Timeout(Duration(minutes: 20)), (t) async {
    appDb = AppDatabase();
    await SeedLoader(appDb).seedIfNeeded();
    await KoReadingPrefs.load();
    try {
      await ScriptSync.instance.refresh().timeout(const Duration(seconds: 20));
    } catch (_) {}
    await UiLang.init();
    UiLang.chosen = true;
    await LearnerPrefs.load();
    await AchievementService.instance.load();
    await DialogueService.instance.ensureLoaded();
    await CurriculumService.instance.ensureLoaded();
    final grammar = await GrammarLesson.loadAll();

    await t.pumpWidget(GermanUniverseApp(startup: ValueNotifier(false)));
    await wait(t, 3000);
    await UiLang.set('en');
    await wait(t, 8000); // 뜻풀이 묶음 받기

    // 1. 언어감각 — 목록 + 한 회차 본문(설명·💡·보기 뜻)
    await open(t, 'sense_list', () => const SenseCourseScreen(), down: 900);
    await open(t, 'sense_lesson', () => const SenseLessonScreen(index: 0), down: 700);
    // 2. 어근·접사 사전 없음 → 문법(독일어앱의 문법 메뉴) 목록 + 한 과
    await open(t, 'grammar_list', () => const GrammarHubScreen());
    if (grammar.isNotEmpty) await open(t, 'grammar_lesson', () => GrammarLessonScreen(lesson: grammar.first), down: 700);
    // 3. 커리큘럼 — 단계 이름·설명·편 수
    await open(t, 'curriculum', () => const CurriculumScreen(), down: 900);
    // 4. 글자·소리 설명 — 글자 목록 + 글자 시트
    nav(t).push(MaterialPageRoute<void>(builder: (_) => const AlphabetScreen()));
    await wait(t, 3000);
    await shot(t, 'alphabet');
    final ctx = nav(t).context;
    final unit = kDeUnits.firstWhere((u) => u.glyph.contains('ä'), orElse: () => kDeUnits.first);
    // ignore: unawaited_futures
    showAlphabetSoundSheet(ctx, unit: unit, color: const Color(0xFF3355AA));
    await wait(t, 2500);
    await shot(t, 'letter_sheet');
    await scroll(t, 700);
    await shot(t, 'letter_sheet_down');
    await UiLang.set('ko');
  });
}
