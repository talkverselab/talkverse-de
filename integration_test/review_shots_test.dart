// 심사 준비 화면 찍기(uk 12-08 공지) — 화면마다 'SHOT:<이름>' 을 찍으면 호스트(tools/pane_shots.py)가 시뮬레이터 화면을 저장한다.
// 실행: python3 tools/pane_shots.py <아이폰 UDID> <출력폴더> integration_test/review_shots_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/l10n.dart';
import 'package:german_universe/data/db/app_database.dart';
import 'package:german_universe/data/db/seed_loader.dart';
import 'package:german_universe/main.dart';
import 'package:german_universe/screens/alphabet_screen.dart';
import 'package:german_universe/screens/chunk_search_screen.dart';
import 'package:german_universe/screens/curriculum_screen.dart';
import 'package:german_universe/screens/dialogue_screen.dart';
import 'package:german_universe/screens/grammar_lesson_screen.dart';
import 'package:german_universe/screens/l0_course_screen.dart';
import 'package:german_universe/screens/login_screen.dart';
import 'package:german_universe/data/purchase.dart';
import 'package:german_universe/screens/paywall_screen.dart';
import 'package:german_universe/screens/sense_course_screen.dart';
import 'package:german_universe/screens/sentence_flashcard_screen.dart';
import 'package:german_universe/screens/speaking_practice_screen.dart';
import 'package:german_universe/screens/topic_vocab_screen.dart';
import 'package:german_universe/screens/ui_lang_select_screen.dart';
import 'package:german_universe/screens/word_flashcard_screen.dart';
import 'package:german_universe/screens/word_freq_screen.dart';
import 'package:german_universe/services/achievement_service.dart';
import 'package:german_universe/services/curriculum_service.dart';
import 'package:german_universe/services/dialogue_service.dart';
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

  NavigatorState nav(WidgetTester t) => t.state<NavigatorState>(find.byType(Navigator).first);

  Future<void> open(WidgetTester t, String name, Widget Function() page, {int ms = 2500}) async {
    nav(t).push(MaterialPageRoute<void>(builder: (_) => page()));
    await wait(t, ms);
    await shot(t, name);
    nav(t).pop();
    await wait(t, 800);
  }

  /// 이용권은 앱에서처럼 시트로 연다(전체 화면으로 열면 검은 바탕이 된다) — 위쪽·맨 아래 두 장.
  Future<void> paywall(WidgetTester t) async {
    PaywallScreen.show(nav(t).context);
    // 상품 받기가 끝난 상태(상품 목록 또는 실패 안내)로 찍는다 — 돌림표 도는 중에 찍지 않게
    for (var i = 0; i < 60 && !Purchase.productsTried.value && Purchase.products.value.isEmpty; i++) {
      await wait(t, 500);
    }
    await wait(t, 1500);
    await shot(t, 'paywall_top');
    final sc = find.descendant(of: find.byType(PaywallScreen), matching: find.byType(Scrollable));
    if (sc.evaluate().isNotEmpty) {
      await t.drag(sc.first, const Offset(0, -1400));
      await wait(t, 800);
    }
    await shot(t, 'paywall_bottom');
    nav(t).pop();
    await wait(t, 800);
  }

  Future<void> tab(WidgetTester t, int i) async {
    await t.tap(find.byType(NavigationDestination).at(i));
    await wait(t, 1200);
  }

  testWidgets('review shots', timeout: const Timeout(Duration(minutes: 25)), (t) async {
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
    final ds = DialogueService.instance;
    final oldEp = ds.byId('r0_friends_a5')!; // 장면 그림 있는 옛 편(무료)
    final newEp = ds.byId('l1_n01')!; // 12-03 새 회화(무료)
    final locked = ds.byId('l2_n30')!; // 잠긴 편

    await t.pumpWidget(GermanUniverseApp(startup: ValueNotifier(false)));
    await wait(t, 3000);

    // ── 한국어 화면
    await shot(t, 'home');
    await tab(t, 1);
    await shot(t, 'tab_learn');
    await tab(t, 2);
    await shot(t, 'tab_progress');
    await tab(t, 3);
    await shot(t, 'tab_profile');
    await tab(t, 0);
    await open(t, 'l0_sentences', () => const L0CourseScreen());
    await open(t, 'curriculum', () => const CurriculumScreen());
    await open(t, 'dialogue_home', () => const DialogueHomeScreen());
    await open(t, 'dialogue_list_r1_friends', () => const DialogueListScreen(region: 'R1', topic: 'friends'));
    await open(t, 'episode_old_with_picture', () => DialogueScreen(dialogue: oldEp), ms: 5000);
    await open(t, 'episode_new_1203', () => DialogueScreen(dialogue: newEp), ms: 4000);
    await open(t, 'episode_locked', () => DialogueScreen(dialogue: locked));
    await open(t, 'speaking_practice', () => const SpeakingPracticeScreen());
    await open(t, 'sentence_cards', () => const SentenceFlashcardScreen());
    await open(t, 'words_cliff', () => const WordFreqScreen(), ms: 3500);
    await open(t, 'word_cards', () => const WordFlashcardScreen(), ms: 3500);
    await open(t, 'words_topic', () => const TopicVocabScreen());
    await open(t, 'alphabet', () => const AlphabetScreen());
    await open(t, 'sense_course', () => const SenseCourseScreen());
    await open(t, 'grammar', () => const GrammarHubScreen());
    // 「동사 활용」은 메뉴에서 숨긴 화면이라 찍지 않는다(스페인어 꼴의 옛 화면, 독일어 자료 없음)
    await open(t, 'chunk_search', () => const ChunkSearchScreen());
    await open(t, 'ui_language_select', () => const UiLangSelectScreen());
    await paywall(t);
    await open(t, 'login', () => const LoginScreen());

    // ── 영어 화면
    await UiLang.set('en');
    await wait(t, 8000); // 뜻풀이 묶음 받기
    await shot(t, 'home');
    await open(t, 'dialogue_list_r1_friends', () => const DialogueListScreen(region: 'R1', topic: 'friends'));
    await open(t, 'episode_old_with_picture', () => DialogueScreen(dialogue: oldEp), ms: 5000);
    await open(t, 'episode_new_1203', () => DialogueScreen(dialogue: newEp), ms: 4000);
    await open(t, 'words_cliff', () => const WordFreqScreen(), ms: 3500);
    await open(t, 'word_cards', () => const WordFlashcardScreen(), ms: 3500);
    await open(t, 'episode_locked', () => DialogueScreen(dialogue: locked));
    await open(t, 'sense_course', () => const SenseCourseScreen());
    await paywall(t);
    await open(t, 'login', () => const LoginScreen());
    await UiLang.set('ko');
  });
}
