// 첫 실행 3컷(내려받기 → 화면 언어 고르기 → 홈) — 앱을 지운 새 설치에서 실제 시작 코드 그대로 돌린다.
// 실행: xcrun simctl uninstall <UDID> com.talkverse.germanUniverse 뒤
//       python3 tools/pane_shots.py <UDID> <출력폴더> integration_test/first_run_shots_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/embed.dart';
import 'package:german_universe/screens/main_screen.dart';
import 'package:german_universe/screens/ui_lang_select_screen.dart';
import 'package:integration_test/integration_test.dart';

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

  Future<void> shot(WidgetTester t, String name) async {
    // ignore: avoid_print
    print('SHOT:$name');
    await wait(t, 2500);
  }

  Future<bool> until(WidgetTester t, Finder f, int sec) async {
    for (var i = 0; i < sec * 2; i++) {
      if (f.evaluate().isNotEmpty) return true;
      await wait(t, 500);
    }
    return false;
  }

  testWidgets('first run', timeout: const Timeout(Duration(minutes: 12)), (t) async {
    await embedInit(standalone: true);
    await t.pumpWidget(embedApp());
    await wait(t, 1500);
    await shot(t, 'F1_first_run_download_ko');
    final lang = await until(t, find.byType(UiLangSelectScreen), 420);
    await wait(t, 800);
    await shot(t, lang ? 'F2_first_run_language_ko' : 'F2_first_run_language_MISSING');
    if (lang) {
      await t.tap(find.descendant(of: find.byType(UiLangSelectScreen), matching: find.byType(FilledButton)).first);
      final home = await until(t, find.byType(MainScreen), 30);
      await wait(t, 2000);
      await shot(t, home ? 'F3_first_run_home_ko' : 'F3_first_run_home_STUCK');
    }
  });
}
