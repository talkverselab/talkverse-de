import 'package:flutter/material.dart' hide Text;
import 'package:flutter/material.dart' as m show Text;
import '../core/tr_text.dart';

import 'l0_course_screen.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../widgets/spanish_decor.dart';
import 'alphabet_screen.dart';
import 'about_screen.dart';
import 'chunk_search_screen.dart';
import 'curriculum_screen.dart';
import 'custom_script_screen.dart';
import 'dialogue_screen.dart';
import '../services/dialogue_service.dart';
import 'grammar_lesson_screen.dart';
import 'profile_screen.dart';
import 'sentence_flashcard_screen.dart';
import 'speaking_practice_screen.dart';
import 'progress_screen.dart';
import 'sense_course_screen.dart';
import 'topic_vocab_screen.dart';
import 'word_flashcard_screen.dart';
import 'word_freq_screen.dart';
import 'word_quiz_screen.dart';
import '../core/l10n.dart';
import '../services/learner_prefs.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;
  final _pane = GlobalKey<NavigatorState>();

  static const List<Widget> _screens = [
    HomeScreen(),
    DialogueHomeScreen(),
    ProgressScreen(),
    ProfileScreen(),
  ];

  static List<NavigationDestination> get _tabs => [
    NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: tr('홈')),
    NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: tr('학습')),
    NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: tr('진행')),
    NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: tr('프로필')),
  ];

  @override
  Widget build(BuildContext context) {
    // 뜻풀이 묶음을 새로 받으면(contentRev) 탭 화면을 다시 만든다 — 화면 언어를 바꾼 직후 홈 카드 제목이 한국어로 남던 것(12-09)
    // 서버 원고를 뒤에서 늦게 받아 회화를 다시 읽었을 때(revision)도 같다(12-25)
    final stack = ListenableBuilder(
      listenable: Listenable.merge([UiLang.contentRev, DialogueService.instance.revision]),
      builder: (_, _) => IndexedStack(key: ValueKey('tabs-${UiLang.contentRev.value}-${DialogueService.instance.revision.value}'), index: _index, children: _screens),
    );
    // 폰(한 화면): 하단 탭 + 내용 전체 화면
    if (!isWide(context)) {
      return Scaffold(
        body: stack,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: _tabs,
        ),
      );
    }
    // 넓은 화면(아이패드·태블릿·폴드 펼침): 레일 + 왼쪽 칸(탭 화면) | 오른쪽 칸(연 화면) — 일본어앱 main_screen 과 같은 구조(2026-11-02).
    // 회화 재생·카드 같은 학습은 openFull 로 전체 화면.
    final w = MediaQuery.sizeOf(context).width;
    final left = (w * 0.34).clamp(300.0, 440.0);
    return Pane(
      navKey: _pane,
      child: NavigatorPopHandler(
        onPopWithResult: (_) => _pane.currentState?.maybePop(),
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  labelType: w >= 900 ? NavigationRailLabelType.all : NavigationRailLabelType.selected,
                  backgroundColor: AppColors.washiDeep,
                  indicatorColor: AppColors.beni.withValues(alpha: 0.12),
                  selectedIconTheme: const IconThemeData(color: AppColors.beniDeep),
                  unselectedIconTheme: const IconThemeData(color: AppColors.muted),
                  selectedLabelTextStyle: const TextStyle(color: AppColors.beni, fontSize: 11, fontWeight: FontWeight.w600),
                  unselectedLabelTextStyle: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w600),
                  destinations: [
                    for (final t in _tabs)
                      NavigationRailDestination(icon: t.icon, selectedIcon: t.selectedIcon, label: Text(t.label)),
                  ],
                  trailing: Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Builder(
                          builder: (ctx) => InkWell(
                            onTap: () => openPane(ctx, (_) => const AboutScreen()),
                            borderRadius: BorderRadius.circular(8),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                              child: Column(mainAxisSize: MainAxisSize.min, children: [
                                const Icon(Icons.info_outline, color: AppColors.muted, size: 22),
                                const SizedBox(height: 4),
                                Text(tr('앱 소개'), style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w600)),
                              ]),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const VerticalDivider(width: 1, thickness: 1, color: AppColors.line),
                SizedBox(width: left, child: stack),
                const VerticalDivider(width: 1, thickness: 1, color: AppColors.line),
                Expanded(
                  child: ClipRect(
                    child: Navigator(
                      key: _pane,
                      onGenerateInitialRoutes: (_, _) => [MaterialPageRoute(builder: (_) => const _PanePlaceholder())],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 오른쪽 칸이 비어 있을 때.
class _PanePlaceholder extends StatelessWidget {
  const _PanePlaceholder();

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.washi,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TileBadge(text: 'DE', size: 56, color: AppColors.deutsch),
              const SizedBox(height: 14),
              Text(
                tr('왼쪽에서 고르면 여기에 열립니다 · 회화 재생·카드는 전체 화면'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cal,
      body: Stack(
        children: [
          const Positioned(top: 0, left: 0, right: 0, height: 280, child: MeshBackdrop()),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Text(
                                'Hallo!',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.tinta,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(width: 6),
                              Text('👋', style: TextStyle(fontSize: 22)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tr('오늘도 시작해요'),
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.tintaLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const StreakChip(days: 1),
                    const SizedBox(width: 8),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.cal,
                        border: Border.all(color: AppColors.gualda),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person, color: AppColors.rojo, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                // 토크버스 커리큘럼(전 언어 공통 CURRICULUM_SPEC, 2026-11-22) — 회화 메뉴 위
                const CurriculumHomeCard(),
                const SizedBox(height: 18),
                Text(
                  tr('오늘의 학습'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.rojo,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 8),
                const _TodayMission(),
                const SizedBox(height: 22),
                Row(
                  children: [
                    SolMark(size: 22),
                    SizedBox(width: 8),
                    Text(
                      tr('메인 메뉴'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppColors.tinta,
                        letterSpacing: 2,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _MenuGrid(),
                const SizedBox(height: 28),
                const BandDivider(),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    tr('독일어유니버스 · 2026'),
                    style: TextStyle(
                      color: AppColors.tintaLight,
                      fontSize: 11,
                      letterSpacing: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 홈 '오늘의 학습' — 첫 미완료 에피소드와 실제 진행도 연결.
class _TodayMission extends StatefulWidget {
  const _TodayMission();

  @override
  State<_TodayMission> createState() => _TodayMissionState();
}

class _TodayMissionState extends State<_TodayMission> {
  Dialogue? _d;
  bool _resume = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// 검수된 회화에서 고른다 — 마지막으로 연 편, 없으면 첫 편(무료). 옛 스타터 편(L1 · 첫 인사, 초안 5편)은 쓰지 않는다(12-08 화면 리뷰).
  Future<void> _load() async {
    final svc = DialogueService.instance;
    await svc.ensureLoaded();
    final last = svc.lastOpenedId != null ? svc.byId(svc.lastOpenedId!) : null;
    final d = last ?? (svc.all.isNotEmpty ? svc.all.first : null);
    if (mounted) {
      setState(() {
        _d = d;
        _resume = last != null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _d;
    if (d == null) return const SizedBox(height: 120);
    return InkWell(
      onTap: () async {
        await openDialogue(context, d);
        _load();
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.rojoDeep, AppColors.rojo],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withValues(alpha: 0.25), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(_resume ? '이어서 읽기' : '오늘의 컷'),
              style: const TextStyle(color: AppColors.gualdaBright, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2),
            ),
            const SizedBox(height: 6),
            Text(
              '${d.emoji} ${tr(d.title)}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.cal, fontSize: 19, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 4),
            Text(
              '${tr(DialogueService.levelKo[d.region] ?? d.region)} · ${tr(DialogueService.topicKo[d.topic] ?? d.topic)} · ${trf('{0}턴', [d.turns.length])}',
              style: TextStyle(color: AppColors.cal.withValues(alpha: 0.85), fontSize: 12),
            ),
            const SizedBox(height: 10),
            Text(
              LearnerPrefs.fill(d.turns.first.tl),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.cal, fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final groups = <(String, List<_MenuItem>)>[
      (tr('정규과정'), [
        _MenuItem(label: tr('토크버스 커리큘럼'), sub: '', badge: '🗺', color: AppColors.rojoDeep,
          builder: (_) => const CurriculumScreen()),
        _MenuItem(label: tr('언어감각 과정'), sub: '', badge: '💡', color: AppColors.ai,
          builder: (_) => const SenseCourseScreen()),
      ]),
      (tr('기초'), [
        _MenuItem(label: tr('알파벳과 발음'), sub: '', badge: 'ü', color: AppColors.er,
          builder: (_) => const AlphabetScreen()),
      ]),
      (tr('문법'), [
        _MenuItem(label: tr('문법'), sub: '', badge: '📘', color: AppColors.rojoDeep,
          builder: (_) => const GrammarHubScreen()),
        // 「동사 활용」 타일은 숨김(2026-12-08, uk 공지) — 독일어 동사 자료(verbs_core.json)가 비어 끝없는 로딩이 나오고,
        // 화면(verb_screen.dart)이 스페인어 앱의 -ar·-er·-ir 묶음·Presente 표 그대로다. 독일어 자료·묶음으로 다시 만든 뒤에 넣는다.
        // 「성·수」 타일은 빈 화면이라 심사 전에 뺌(2026-11-22) — 화면이 생기면 다시 넣는다.
      ]),
      // 메뉴 이름·배지에 내부 코드(L0~L4·TC·Gf 등)를 쓰지 않는다(외부 리뷰 12-13)
      (tr('회화'), [
        // L0 자주 쓰는 문장(2026-12-02) — 회화에 앞서 가장 많이 쓰는 문장부터. 전부 무료.
        _MenuItem(label: tr('자주 쓰는 문장'), sub: '', badge: '💬', color: AppColors.oliva,
          builder: (_) => const L0CourseScreen()),
        _MenuItem(label: tr('회화'), sub: '', badge: '🗣', color: AppColors.rojo,
          builder: (_) => const DialogueHomeScreen()),
        // AI 회화 작성(일본어앱 맞춤 회화 이식, CURRICULUM_SPEC §11) — kCustomScriptLive 로 켜고 끔(2026-11-29 공개)
        if (kCustomScriptLive)
          _MenuItem(label: tr('AI 회화 작성'), sub: '', badge: '✨', color: AppColors.rojoDeep,
            builder: (_) => const CustomScriptScreen()),
        _MenuItem(label: tr('문장 말하기'), sub: tr('한글 보고 독일어로'), badge: '🎙', color: AppColors.rojo,
          builder: (_) => const SpeakingPracticeScreen()),
        _MenuItem(label: tr('문장 카드'), sub: '', badge: '🃏', color: AppColors.tinta,
          builder: (_) => const SentenceFlashcardScreen()),
        _MenuItem(label: tr('표현'), sub: '', badge: '🧳', color: AppColors.rojoLight,
          builder: (_) => TopicVocabScreen(
              title: tr('주제별 표현'),
              asset: 'assets/data/vocab/travel_expressions.json')),
      ]),
      (tr('단어'), [
        _MenuItem(label: tr('자주 쓰는 단어'), sub: '', badge: '📈', color: AppColors.mar,
          builder: (_) => const WordFreqScreen()),
        _MenuItem(label: tr('주제별 단어'), sub: '', badge: '🏷', color: AppColors.oliva,
          builder: (_) => const TopicVocabScreen()),
        _MenuItem(label: tr('단어 카드'), sub: '', badge: '🔁', color: AppColors.gualdaDeep,
          builder: (_) => const WordFlashcardScreen()),
        _MenuItem(label: tr('단어 복습 퀴즈'), sub: '', badge: '❓', color: AppColors.oliva,
          builder: (_) => const WordQuizScreen()),
      ]),
      (tr('참고'), [
        _MenuItem(label: tr('청크 검색'), sub: '', badge: '🔍', color: AppColors.gualdaDeep,
          builder: (_) => const ChunkSearchScreen()),
      ]),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (title, items) in groups) ...[
          Padding(
            padding: const EdgeInsets.only(top: 6, bottom: 8),
            child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.tintaLight)),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 150, // 고정 높이 — 아이패드 왼쪽 좁은 칸(300~440)에서 비율로 잡으면 아래가 넘친다
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => _MenuTile(item: items[i]),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _MenuItem {
  final String label;
  final String sub;
  final String badge;
  final Color color;
  final WidgetBuilder builder;
  _MenuItem({
    required this.label,
    required this.sub,
    required this.badge,
    required this.color,
    required this.builder,
  });
}

class _MenuTile extends StatelessWidget {
  final _MenuItem item;
  const _MenuTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openPane(context, item.builder),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cal,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.gualda),
          boxShadow: const [
            BoxShadow(color: Color(0x1A32325D), blurRadius: 5, offset: Offset(0, 2), spreadRadius: -1),
            BoxShadow(color: Color(0x14000000), blurRadius: 3, offset: Offset(0, 1), spreadRadius: -1),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TileBadge(text: item.badge, size: 44, color: item.color),
              const SizedBox(height: 8),
              // 낱말 중간에서 끊지 않는다 — 가장 긴 낱말이 타일 폭에 들어가게 글자를 줄인다(NOTICES 12-10 00:40, 「커리큘/럼」「pronunciatio/n」)
              _WordSafeLabel(item.label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.tinta)),
              // 밑줄 글(배우는 말로 쓴 메뉴 이름)은 뺐다 — 화면 언어에 섞이지 않게(12-08 화면 리뷰). 남은 것은 L0~L4 뿐.
              if (item.sub.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  item.sub,
                  style: const TextStyle(fontSize: 10, color: AppColors.tintaLight),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 낱말 안에서는 줄을 바꾸지 않는 타일 이름 — 글자 사이에 줄바꿈 금지 표시(U+2060)를 넣고, 가장 긴 낱말이 폭에 들어가도록 글자 크기를 줄인다.
class _WordSafeLabel extends StatelessWidget {
  final String text;
  final TextStyle style;
  const _WordSafeLabel(this.text, {required this.style});

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final words = text.split(' ').where((w) => w.isNotEmpty).toList();
        var widest = 0.0;
        for (final w in words) {
          final tp = TextPainter(text: TextSpan(text: w, style: style), textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context))..layout();
          if (tp.width > widest) widest = tp.width;
        }
        final scale = (c.maxWidth.isFinite && widest > c.maxWidth && widest > 0) ? (c.maxWidth / widest) * 0.98 : 1.0;
        final joined = words.map((w) => w.characters.join('\u2060')).join(' ');
        return m.Text(joined, textAlign: TextAlign.center, maxLines: 3, style: style.copyWith(fontSize: (style.fontSize ?? 13) * scale));
      });
}
