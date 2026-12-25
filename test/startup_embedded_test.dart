import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/ui_lang.dart';
import 'package:german_universe/data/db/seed_loader.dart';
import 'package:german_universe/embed.dart';
import 'package:german_universe/screens/ui_lang_select_screen.dart';
import 'package:german_universe/services/script_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 대답이 영영 오지 않는 인터넷.
class _Hang implements HttpClient {
  static int asked = 0;
  @override
  Future<HttpClientRequest> getUrl(Uri url) {
    asked++;
    return Completer<HttpClientRequest>().future;
  }

  @override
  dynamic noSuchMethod(Invocation i) => null;
}

class _Net extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _Hang();
}

/// 통합 앱처럼 켠다(`embedInit()` — embedded). 서버가 전혀 대답하지 않아도 첫 화면은 바로, 다음 화면은 정한 시간 안에(12-25).
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Directory.systemTemp.createTempSync('startup_embedded');
  const prefix = 'packages/german_universe/';
  final packed = <String>{}; // 패키지 경로로 읽은 것
  setUpAll(() {
    final m = binding.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    // 시험에서는 이 저장소가 뿌리 앱이라 에셋에 패키지 접두가 없다 — 통합 앱에서처럼 접두로 찾게 한다
    m.setMockMessageHandler('flutter/assets', (msg) async {
      final key = Uri.decodeFull(String.fromCharCodes(msg!.buffer.asUint8List(msg.offsetInBytes, msg.lengthInBytes)));
      if (!key.startsWith(prefix)) return null;
      final f = File(key.substring(prefix.length));
      if (!f.existsSync()) return null;
      packed.add(key.substring(prefix.length));
      return ByteData.sublistView(f.readAsBytesSync());
    });
    HttpOverrides.global = _Net();
  });
  tearDownAll(() {
    HttpOverrides.global = null;
    UiLang.debugSet('ko');
    try {
      dir.deleteSync(recursive: true);
    } catch (_) {}
  });

  testWidgets('통합 앱: 서버가 대답하지 않아도 시작 화면이 바로 나오고, 8초 남짓이면 다음 화면으로 넘어간다', (t) async {
    SharedPreferences.setMockInitialValues({});
    final w = Stopwatch()..start();
    await t.runAsync(() => embedInit());
    expect(embedded, isTrue);
    expect(w.elapsed, lessThan(const Duration(seconds: 2)), reason: '서버를 기다리면 안 된다');
    await t.pumpWidget(embedApp(onSwitchLanguage: () {}));
    expect(find.byType(StartScreen), findsOneWidget);
    expect(find.text('Deutsch'), findsOneWidget);

    for (var i = 0; i < 120 && find.byType(StartScreen).evaluate().isNotEmpty; i++) {
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await t.pump();
    }
    expect(find.byType(StartScreen), findsNothing);
    expect(w.elapsed, lessThan(const Duration(seconds: 11)));
    expect(find.byType(UiLangSelectScreen), findsOneWidget); // 첫 실행 = 화면 언어 고르기
    expect(UiLang.code, 'en'); // 시험 기기 언어
    expect(_Hang.asked, greaterThanOrEqualTo(3)); // 원고 목록 + 그림 목록 둘
    expect(packed, containsAll(['assets/data/version.json', 'assets/data/script_rev.json', 'assets/data/i18n/en.json']));
    final words = await t.runAsync(() => SeedLoader(appDb).wordCount());
    expect(words, greaterThan(1000)); // 낱말은 다음 화면이 열리기 전에 채워져 있다
    // 두 번째로 열 때(통합 앱에서 다른 언어에 갔다 옴)는 시작 화면 없이
    await t.pumpWidget(const SizedBox());
    await t.runAsync(() => embedInit());
    await t.pumpWidget(embedApp());
    expect(find.byType(StartScreen), findsNothing);
    await t.runAsync(() => appDb.close());
  });

  test('서버 원고는 3초까지만 기다린다', () => expect(ScriptSync.startupWait, const Duration(seconds: 3)));
}
