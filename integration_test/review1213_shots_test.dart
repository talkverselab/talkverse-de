// 외부 리뷰 12-13 확인 컷 — 홈 메뉴(내부 코드 없앤 이름)·L0 상황 지도(영어 화면)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/l10n.dart';
import 'package:german_universe/data/db/app_database.dart';
import 'package:german_universe/data/db/seed_loader.dart';
import 'package:german_universe/main.dart';
import 'package:german_universe/screens/l0_course_screen.dart';
import 'package:german_universe/services/achievement_service.dart';
import 'package:german_universe/services/ko_reading.dart';
import 'package:german_universe/services/learner_prefs.dart';
import 'package:german_universe/services/script_sync.dart';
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

  var n = 0;
  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 1500);
    n++;
    // ignore: avoid_print
    print('SHOT:${n.toString().padLeft(2, '0')}_${name}_${UiLang.code}');
    await wait(t, 2500);
  }

  testWidgets('review 12-13 shots', timeout: const Timeout(Duration(minutes: 10)), (t) async {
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
    await t.pumpWidget(GermanUniverseApp(startup: ValueNotifier(false)));
    await wait(t, 3000);
    await UiLang.set('en');
    await wait(t, 6000);
    await shot(t, 'home');
    final nav = t.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute<void>(builder: (_) => const L0CourseScreen()));
    await wait(t, 3000);
    await t.drag(find.byType(Scrollable).last, const Offset(0, -260));
    await wait(t, 1200);
    await shot(t, 'l0_map');
    await UiLang.set('ko');
  });
}
