import 'dart:convert';
import '../core/cliff.dart';
import 'dart:math';

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/embed_env.dart';

import '../core/prefs.dart';
import '../data/entitlement.dart';
import 'dialogue_service.dart';

/// 토크버스 커리큘럼 — 전 언어 공통 기준(`~/talkverse/CURRICULUM_SPEC.md`, 2026-11-22).
///
/// 회화 레벨(R0~R5)에서 학습자가 다이얼로그 3·5·10편을 골라 코스로 묶고 → 편마다 듣기·확인 문제 → 코스 시험 80% 이상이면 통과.
/// 틀린 문제·연습한 줄은 간격 반복(1일 → 3일 → 7일) 복습 대기열에. 하루 목표(새 편 1·2·3 + 복습)와 연속 일수.
/// 저장 = 기기(`curriculum_v1`, 키 이름은 전 언어 같게 — Prefs 가 언어 접두를 붙인다). 서버 동기화는 나중에 uk 가 붙인다.

/// 간격 반복 간격(일). 맞히면 다음 간격, 틀리면 처음(1일)으로. 마지막(7일)을 맞히면 대기열에서 졸업.
const kReviewSteps = [1, 3, 7];

/// 회화 레벨(독일어앱은 R0~R5 — 편이 있는 것만 보인다).
const kCurriculumLevels = ['R0', 'R1', 'R2', 'R3', 'R4', 'R5'];

/// 통과 기준(%) — 사용자 원문 「80% 이상이 넘으면 코스가 넘어가고」.
const kPassPercent = 80;

/// 점수 = 정답 수 / 문제 수, 소수점 버림.
int scorePercent(int correct, int total) => total <= 0 ? 0 : (correct * 100) ~/ total;
bool isPass(int correct, int total) => scorePercent(correct, total) >= kPassPercent;

String ymd(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
DateTime parseYmd(String s) {
  final p = s.split('-').map(int.parse).toList();
  return DateTime(p[0], p[1], p[2]);
}
String addDays(String day, int n) {
  final d = parseYmd(day);
  return ymd(DateTime(d.year, d.month, d.day + n));
}

/// 복습 한 줄. lineId = `<편id>#<턴번호>`.
class ReviewItem {
  final String lineId;
  String due; // yyyy-MM-dd
  int step; // kReviewSteps 의 몇 번째 간격까지 왔나
  ReviewItem(this.lineId, this.due, this.step);
  factory ReviewItem.fromJson(Map j) => ReviewItem('${j['lineId']}', '${j['due']}', (j['step'] as num?)?.toInt() ?? 0);
  Map<String, dynamic> toJson() => {'lineId': lineId, 'due': due, 'step': step};
  String get dialogueId => lineId.split('#').first;
  int get turn => int.tryParse(lineId.split('#').last) ?? 0;
}

class Course {
  final String id;
  final List<String> dialogueIds;
  final List<String> practiced;
  final List<int> examScores;
  String? passedAt;
  Course(this.id, this.dialogueIds, {List<String>? practiced, List<int>? examScores, this.passedAt})
      : practiced = practiced ?? [],
        examScores = examScores ?? [];
  factory Course.fromJson(Map j) => Course(
        '${j['id']}',
        [for (final x in (j['dialogueIds'] as List? ?? const [])) '$x'],
        practiced: [for (final x in (j['practiced'] as List? ?? const [])) '$x'],
        examScores: [for (final x in (j['examScores'] as List? ?? const [])) (x as num).toInt()],
        passedAt: j['passedAt'] as String?,
      );
  Map<String, dynamic> toJson() => {'id': id, 'dialogueIds': dialogueIds, 'practiced': practiced, 'examScores': examScores, 'passedAt': passedAt};
  bool get allPracticed => dialogueIds.every(practiced.contains);
  bool get passed => passedAt != null;
}

/// `curriculum_v1` 한 벌. 기준 형식 + `today`(오늘 한 양 — 홈 카드 진행 막대용, 기준 문서에 없는 칸이라 uk 에 알림).
class CurriculumState {
  String? level;
  int dailyGoal; // 새 편 수: 1 가볍게 · 2 보통 · 3 집중
  Course? course;
  final List<String> passedDialogues;
  final List<ReviewItem> review;
  int streakCount;
  String? streakLastDay;
  String? todayDay;
  int todayNew, todayReview;

  /// 하루 새 편 수 — 단계 JSON 의 daily(light·normal·focus) 값. 저장하지 않음(서비스가 단계에 맞춰 넣는다). 없으면 dailyGoal(1·2·3) 그대로.
  int? dailyTarget;

  CurriculumState({
    this.level,
    this.dailyGoal = 2,
    this.course,
    List<String>? passedDialogues,
    List<ReviewItem>? review,
    this.streakCount = 0,
    this.streakLastDay,
    this.todayDay,
    this.todayNew = 0,
    this.todayReview = 0,
  })  : passedDialogues = passedDialogues ?? [],
        review = review ?? [];

  factory CurriculumState.fromJson(Map j) {
    final st = (j['streak'] as Map?) ?? const {};
    final td = (j['today'] as Map?) ?? const {};
    return CurriculumState(
      level: stageKeyOf(j['level']),
      dailyGoal: (j['dailyGoal'] as num?)?.toInt() ?? 2,
      course: j['course'] is Map ? Course.fromJson(j['course'] as Map) : null,
      passedDialogues: [for (final x in (j['passedDialogues'] as List? ?? const [])) '$x'],
      review: [for (final x in (j['review'] as List? ?? const [])) if (x is Map) ReviewItem.fromJson(x)],
      streakCount: (st['count'] as num?)?.toInt() ?? 0,
      streakLastDay: st['lastDay'] as String?,
      todayDay: td['day'] as String?,
      todayNew: (td['new'] as num?)?.toInt() ?? 0,
      todayReview: (td['review'] as num?)?.toInt() ?? 0,
    );
  }
  Map<String, dynamic> toJson() => {
        'level': level,
        'dailyGoal': dailyGoal,
        'course': course?.toJson(),
        'passedDialogues': passedDialogues,
        'review': [for (final r in review) r.toJson()],
        'streak': {'count': streakCount, 'lastDay': streakLastDay},
        'today': {'day': todayDay, 'new': todayNew, 'review': todayReview},
      };

  void _rollDay(String today) {
    if (todayDay == today) return;
    todayDay = today;
    todayNew = 0;
    todayReview = 0;
  }

  /// 오늘 복습할 줄(기한이 오늘이거나 지난 것).
  List<ReviewItem> dueReview(String today) => review.where((r) => r.due.compareTo(today) <= 0).toList();

  /// 오늘 남은 새 편 수.
  int newLeft(String today) => max(0, (dailyTarget ?? dailyGoal) - (todayDay == today ? todayNew : 0));

  /// 오늘 분량을 다 했나(복습 0 + 새 편 목표 채움).
  bool dayDone(String today) => dueReview(today).isEmpty && newLeft(today) == 0;

  /// 줄을 대기열에 넣는다(이미 있으면 그대로). 내일부터.
  void enqueue(String lineId, String today) {
    if (review.any((r) => r.lineId == lineId)) return;
    review.add(ReviewItem(lineId, addDays(today, kReviewSteps[0]), 0));
  }

  /// 복습·연습 문제 한 개의 결과. 맞히면 다음 간격(마지막을 맞히면 졸업), 틀리면 1일 뒤 처음 간격으로.
  void grade(String lineId, bool correct, String today, {bool countReview = true}) {
    _rollDay(today);
    final i = review.indexWhere((r) => r.lineId == lineId);
    if (countReview && i >= 0 && review[i].due.compareTo(today) <= 0) todayReview++;
    if (!correct) {
      if (i >= 0) {
        review[i]
          ..step = 0
          ..due = addDays(today, kReviewSteps[0]);
      } else {
        review.add(ReviewItem(lineId, addDays(today, kReviewSteps[0]), 0));
      }
      _touchStreak(today);
      return;
    }
    if (i < 0) return _touchStreak(today);
    final next = review[i].step + 1;
    if (next >= kReviewSteps.length) {
      review.removeAt(i);
    } else {
      review[i]
        ..step = next
        ..due = addDays(today, kReviewSteps[next]);
    }
    _touchStreak(today);
  }

  /// 편 연습을 마침 — 코스의 연습 표시 + 오늘 새 편 +1 + 그 편 줄을 대기열에.
  void markPracticed(String dialogueId, Iterable<int> turns, String today) {
    _rollDay(today);
    final c = course;
    if (c != null && c.dialogueIds.contains(dialogueId) && !c.practiced.contains(dialogueId)) {
      c.practiced.add(dialogueId);
      todayNew++;
    }
    for (final t in turns) {
      enqueue('$dialogueId#$t', today);
    }
    _touchStreak(today);
  }

  /// 코스 시험 결과. 통과면 코스 완료·통과 편 기록, 아니면 틀린 편의 연습 표시를 지워 다시 연습하게.
  bool recordExam(int correct, int total, Set<String> wrongDialogues, String today, {int pass = kPassPercent}) {
    final c = course;
    if (c == null) return false;
    final s = scorePercent(correct, total);
    c.examScores.add(s);
    if (s >= pass) {
      c.passedAt = today;
      for (final id in c.dialogueIds) {
        if (!passedDialogues.contains(id)) passedDialogues.add(id);
      }
      return true;
    }
    c.practiced.removeWhere(wrongDialogues.contains);
    return false;
  }

  /// 오늘 분량을 처음 다 했을 때 연속 일수를 올린다(어제도 했으면 +1, 아니면 1).
  void _touchStreak(String today) {
    if (!dayDone(today) || streakLastDay == today) return;
    streakCount = streakLastDay == addDays(today, -1) ? streakCount + 1 : 1;
    streakLastDay = today;
  }

  /// 화면에 보일 연속 일수(어제·오늘 끊기지 않았을 때만).
  int streakShown(String today) => streakLastDay == today || streakLastDay == addDays(today, -1) ? streakCount : 0;
}

/// 확인 문제 한 개.
class CurQuestion {
  final String dialogueId;
  final int turn;
  final String kind; // meaning · blank
  final String prompt; // 보여 줄 줄(빈칸이면 ＿＿ 가 들어간 글)
  final String hint; // 아래 작은 글(뜻 고르기 = 없음, 빈칸 = 우리말 뜻)
  final List<String> choices;
  final int answer;
  const CurQuestion(this.dialogueId, this.turn, this.kind, this.prompt, this.hint, this.choices, this.answer);
  String get lineId => '$dialogueId#$turn';
}

/// 편의 줄로 문제를 만든다 — 뜻 고르기(4지선다)와 빈칸 낱말 고르기를 번갈아. 줄 수만큼, 최대 [limit].
/// [pool] = 오답 보기를 뽑을 다른 편들(같은 레벨). 같은 [seed] 면 같은 문제.
List<CurQuestion> buildQuestions(Dialogue d, {required int limit, List<Dialogue> pool = const [], int seed = 0, Set<int>? onlyTurns}) {
  final rnd = Random(seed ^ d.id.hashCode);
  final turns = d.turns.where((t) => t.tl.trim().isNotEmpty && t.ko.trim().isNotEmpty && (onlyTurns == null || onlyTurns.contains(t.num))).toList()..shuffle(rnd);
  final kos = <String>{for (final t in d.turns) t.ko.trim(), for (final p in pool) for (final t in p.turns) t.ko.trim()}..removeWhere((s) => s.isEmpty);
  final words = <String>{for (final t in d.turns) for (final l in t.lemmas) l.surface, for (final p in pool) for (final t in p.turns) for (final l in t.lemmas) l.surface}
    ..removeWhere((s) => s.trim().isEmpty);
  final out = <CurQuestion>[];
  for (final t in turns) {
    if (out.length >= limit) break;
    final ja = t.tl;
    final lem = t.lemmas.where((l) => l.surface.length >= 2 && ja.contains(l.surface)).toList();
    if (out.length.isOdd && lem.isNotEmpty && words.length >= 4) {
      final l = lem[rnd.nextInt(lem.length)];
      final wrong = (words.toList()..remove(l.surface)..shuffle(rnd)).take(3).toList();
      final ch = [l.surface, ...wrong]..shuffle(rnd);
      out.add(CurQuestion(d.id, t.num, 'blank', ja.replaceFirst(l.surface, '____'), t.ko, ch, ch.indexOf(l.surface)));
      continue;
    }
    final right = t.ko.trim();
    final wrong = (kos.toList()..remove(right)..shuffle(rnd)).take(3).toList();
    if (wrong.length < 3) continue;
    final ch = [right, ...wrong]..shuffle(rnd);
    out.add(CurQuestion(d.id, t.num, 'meaning', ja, '', ch, ch.indexOf(right)));
  }
  return out;
}

/// 코스 시험 문제 수: 편당 최소 3, 전체 최대 30.
int examPerDialogue(int dialogues) => dialogues <= 0 ? 0 : max(3, min(10, 30 ~/ dialogues));

/// 추천으로 채우기: 아직 통과·선택 안 한 편에서 주제가 겹치지 않게 돌아가며.
List<String> recommend(List<Dialogue> levelList, Set<String> passed, Set<String> picked, int count) {
  final left = levelList.where((d) => !passed.contains(d.id) && !picked.contains(d.id)).toList();
  final byIsland = <String, List<Dialogue>>{};
  for (final d in left) {
    byIsland.putIfAbsent(d.topic, () => []).add(d);
  }
  final usedIslands = <String>{
    for (final id in picked)
      for (final d in levelList)
        if (d.id == id) d.topic
  };
  final out = <String>[];
  var round = 0;
  while (out.length + picked.length < count && byIsland.values.any((l) => l.length > round)) {
    for (final isl in [...byIsland.keys.where((k) => !usedIslands.contains(k)), ...byIsland.keys.where(usedIslands.contains)]) {
      if (out.length + picked.length >= count) break;
      final l = byIsland[isl]!;
      if (l.length > round) out.add(l[round].id);
    }
    round++;
  }
  return out;
}

/// 진도의 `level` 칸 → 단계 키('1'~'5'). 옛 회화 레벨(R0~R5)은 기본 대응으로 바꿔 읽는다(CURRICULUM_SPEC §12).
String? stageKeyOf(Object? v) {
  if (v == null) return null;
  final s = '$v';
  const old = {'R0': '1', 'R1': '1', 'R2': '2', 'R3': '3', 'R4': '4', 'R5': '5'};
  return old[s] ?? s;
}

/// 커리큘럼 단계 한 개(서버 DB `GET /api/curriculum/<언어>` 의 stages[] — 앱 안 기본값 `assets/curriculum_de.json`).
class CurStage {
  final String key; // '1'..'5' (JSON 을 못 읽어 회화 레벨로 돌아갈 때는 'R0'..)
  final String title, desc;
  final List<String> dialogueIds;
  final List<int> pick;
  final int pass;
  final Map<String, int> daily; // light·normal·focus → 하루 새 편 수
  final bool free; // 이용권 없이 열림(서버 값, 없으면 1단계만 true — PAYWALL_SPEC §2)
  const CurStage(this.key, this.title, this.desc, this.dialogueIds, {this.pick = const [3, 5, 10], this.pass = kPassPercent, this.daily = const {}, this.free = false});
  factory CurStage.fromJson(Map j) => CurStage(
        '${j['n']}',
        '${j['title'] ?? '${j['n']}단계'}',
        '${j['desc'] ?? ''}',
        [for (final x in (j['dialogueIds'] as List? ?? const [])) '$x'],
        pick: [for (final x in (j['pick'] as List? ?? const [3, 5, 10])) (x as num).toInt()],
        pass: (j['pass'] as num?)?.toInt() ?? kPassPercent,
        daily: {for (final e in ((j['daily'] as Map?) ?? const {}).entries) if (e.value is num) '${e.key}': (e.value as num).toInt()},
        free: j['free'] is bool ? j['free'] as bool : '${j['n']}' == '1',
      );
}

/// 단계 목록(rev 와 함께). JSON 을 못 읽으면 null → 회화 레벨(R0~R5)로 돈다.
class CurPlan {
  final int rev;
  final List<CurStage> stages;
  final int freeSteps, freeSenseLevels; // 문법 스텝·언어감각 급의 무료 한도(PAYWALL_SPEC §2)
  const CurPlan(this.rev, this.stages, {this.freeSteps = 2, this.freeSenseLevels = 5});
  static CurPlan? parse(String raw) {
    try {
      final j = json.decode(raw) as Map;
      final st = [for (final s in (j['stages'] as List? ?? const [])) if (s is Map) CurStage.fromJson(s)];
      if (st.isEmpty) return null;
      return CurPlan((j['rev'] as num?)?.toInt() ?? 0, st,
          freeSteps: (j['freeSteps'] as num?)?.toInt() ?? 2, freeSenseLevels: (j['freeSenseLevels'] as num?)?.toInt() ?? 5);
    } catch (_) {
      return null;
    }
  }
}

class CurriculumService {
  CurriculumService._();
  static final CurriculumService instance = CurriculumService._();
  static const key = 'curriculum_v1';

  CurriculumState state = CurriculumState();
  bool _loaded = false;
  final ValueNotifier<int> changed = ValueNotifier(0);

  /// 테스트에서 날짜를 고정할 때.
  @visibleForTesting
  DateTime Function() now = DateTime.now;
  String get today => ymd(now());

  static const planUrl = 'https://talkverse.uk/api/curriculum/de';
  static const _planAsset = 'assets/curriculum_de.json';
  static const _planCache = 'curriculum_plan';

  /// 단계 목록 — 서버 rev 가 더 높으면 서버 것, 아니면 앱 안 기본값. 둘 다 못 읽으면 null(회화 레벨로).
  CurPlan? plan;

  /// 시험용 — 서버 요청을 바꿔 끼운다(null 을 돌려주면 못 받음).
  @visibleForTesting
  Future<String?> Function(String url)? fetchOverride;

  @visibleForTesting
  void resetForTest() {
    _loaded = false;
    plan = null;
    state = CurriculumState();
  }

  Future<void> _loadPlan() async {
    CurPlan? bundled, cached;
    try {
      bundled = CurPlan.parse(utf8.decode((await rootBundle.load(assetPath(_planAsset))).buffer.asUint8List()));
    } catch (_) {}
    final c = (await Prefs.getInstance()).getString(_planCache);
    if (c != null) cached = CurPlan.parse(c);
    plan = (cached != null && (bundled == null || cached.rev > bundled.rev)) ? cached : bundled;
  }

  /// 서버 단계 목록을 확인 — rev 가 더 높으면 받아 두고 바꿔 씀(문법 스텝 서버 받기와 같은 방식). 바뀌면 true.
  Future<bool> refreshPlan() async {
    try {
      final raw = await (fetchOverride ?? _get)(planUrl);
      if (raw == null) return false;
      final p = CurPlan.parse(raw);
      if (p == null || p.rev <= (plan?.rev ?? -1)) return false;
      await (await Prefs.getInstance()).setString(_planCache, raw);
      plan = p;
      applyStage();
      changed.value++;
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<String?> _get(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final req = await client.getUrl(Uri.parse(url));
      req.headers.set(HttpHeaders.userAgentHeader, 'talkverse-de/0.1');
      final res = await req.close().timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return null;
      return await res.transform(utf8.decoder).join();
    } finally {
      client.close(force: true);
    }
  }

  /// 보이는 단계 키(편이 1개 이상인 것만, 순서대로).
  List<String> get levels {
    final p = plan;
    if (p == null) return [for (final l in kCurriculumLevels) if (DialogueService.instance.count(l) > 0) l];
    return [for (final s in p.stages) if (stageAll(s.key).isNotEmpty) s.key];
  }

  CurStage? stage(String key) => plan?.stages.where((s) => s.key == key).firstOrNull;

  /// 단계 이름 — JSON 이 있으면 「1단계」 등, 없으면 회화 레벨 이름.
  String stageTitle(String key) => stage(key)?.title ?? '${levelLabel(key)} ${DialogueService.levelKo[key] ?? ''}'.trim();
  String stageDesc(String key) => stage(key)?.desc ?? '';
  /// 이용권 없이 열리는 단계인가(서버 free, JSON 이 없으면 첫 단계만).
  bool stageFree(String key) {
    final st = stage(key);
    if (st != null) return st.free;
    final lv = levels;
    return lv.isNotEmpty && lv.first == key;
  }

  /// 회화 목록에서 이 편이 무료인가 — 편 파일에 `free` 가 붙은 편(2026-12-02 사용자 「L0 L1(반)은 무료, L2 L3 L4 는 5개씩만」,
  /// 베트남어앱 12d7987 과 같은 방식: R0 전부 · R1 절반 · R2~R5 다섯 편씩 — tools/free_episodes_de.py)과 옛 L1 이야기.
  /// 편 파일은 서버 원고(ScriptSync)로도 오므로 새 빌드 없이 바꿀 수 있다. 커리큘럼 단계의 무료 여부([stageFree])와는 따로다(단계 = 들어갈 수 있나, 편 = 열 수 있나).
  bool dialogueFree(Dialogue d) => d.region == 'L1' || d.free;

  /// 이 편이 지금 잠겼는가 — 이용권이 없고 무료 편도 아닐 때. 회화 목록과 커리큘럼 코스(편 고르기·연습·시험)가 이 한 규칙을 쓴다.
  /// 단계가 무료([stageFree])여도 그 안의 편은 편마다 본다 — 1단계에 든 R1 뒤 절반은 코스에서도 잠긴다.
  /// 앱의 회화 목록에 든 편만 본다 — 「내 맞춤 회화」로 만든 편은 여기 규칙이 아니다(그쪽 한도는 따로).
  bool dialogueLocked(Dialogue d) => !Entitlement.premium && !dialogueFree(d) && DialogueService.instance.byId(d.id) != null;

  /// 첫 대사가 보이는 카드(홈 · 회화 첫 화면)에 올릴 편 — 마지막으로 연 편, 없거나 지금 잠겼으면 열려 있는 첫 편.
  /// 기간제 이용권이 끝나면 전에 열었던 유료 편이 「마지막으로 연 편」으로 남아 있다(12-29).
  Dialogue? get cardDialogue {
    final ds = DialogueService.instance;
    final last = ds.lastOpenedId == null ? null : ds.byId(ds.lastOpenedId!);
    return last != null && !dialogueLocked(last) ? last : ds.all.where((d) => !dialogueLocked(d)).firstOrNull;
  }

  /// 코스의 편 가운데 지금 열 수 있는 편 — 연습 목록·시험이 쓴다. 잠긴 편이 섞인 옛 코스도 열 수 있는 편만 다 연습하면 시험이 열린다.
  List<Dialogue> courseOpen(Course c) => [
        for (final id in c.dialogueIds)
          if (DialogueService.instance.byId(id) case final d? when !dialogueLocked(d)) d
      ];

  /// 시험이 열렸는가 — 코스에서 지금 열 수 있는 편을 모두 연습했으면.
  bool examReady(Course c) {
    final open = courseOpen(c);
    return open.isNotEmpty && open.every((d) => c.practiced.contains(d.id));
  }

  int get freeSteps => plan?.freeSteps ?? 2;
  int get freeSenseLevels => plan?.freeSenseLevels ?? 5; // S5 까지 무료(전 언어 통일 2026-11-29)

  /// 통과 점수(단계 JSON 의 pass, 없으면 80) — 시험 판정과 화면 문구 둘 다.
  int passFor(String? key) => (key == null ? null : stage(key)?.pass) ?? kPassPercent;

  /// 하루 목표(1 가볍게·2 보통·3 집중) → 단계 JSON 의 daily 값을 진도에 넣는다(없으면 1·2·3).
  void applyStage() {
    const tier = {1: 'light', 2: 'normal', 3: 'focus'};
    final k = state.level;
    state.dailyTarget = k == null ? null : stage(k)?.daily[tier[state.dailyGoal]];
  }

  List<int> pickSizes(String? key) => (key == null ? null : stage(key)?.pick) ?? const [3, 5, 10];

  /// 편이 든 단계(문제 오답 보기를 같은 단계에서).
  List<Dialogue> poolFor(Dialogue d) {
    for (final k in levels) {
      final l = levelList(k);
      if (l.any((x) => x.id == d.id)) return l;
    }
    return DialogueService.instance.list(region: d.region);
  }

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    await DialogueService.instance.ensureLoaded();
    await _loadPlan();
    refreshPlan(); // 뒤에서 — 서버가 없거나(배포 전 404) 오프라인이면 앱 안 기본값 그대로
    final raw = (await Prefs.getInstance()).getString(key);
    if (raw != null) {
      try {
        state = CurriculumState.fromJson(json.decode(raw) as Map);
      } catch (_) {}
    }
    applyStage();
    _loaded = true;
  }

  Future<void> save() async {
    applyStage(); // 단계·하루 목표가 바뀌었을 수 있다
    await (await Prefs.getInstance()).setString(key, json.encode(state.toJson()));
    changed.value++;
  }

  /// 단계의 편 — JSON 의 dialogueIds 순서, 앱에 없는 id 는 건너뜀. JSON 이 없으면 회화 레벨 그대로.
  /// 이용권이 없으면 잠긴 편은 뺀다 — 코스 고르기·추천·연습·시험·단계 통과가 모두 열 수 있는 편만으로 돈다(vi 와 같음, 2026-12-03).
  /// 이용권을 사면 전부 들어온다. 단계에 든 편 전부는 [stageAll].
  List<Dialogue> levelList([String? level]) => [for (final d in stageAll(level)) if (!dialogueLocked(d)) d];

  /// 단계의 편 전부(잠긴 편 포함) — 단계 목록에 그 단계를 보일지, 잠긴 단계 타일의 편 수.
  List<Dialogue> stageAll([String? level]) {
    final k = level ?? state.level;
    final st = k == null ? null : stage(k);
    if (plan == null || st == null) return plan == null ? DialogueService.instance.list(region: k) : const [];
    return [for (final id in st.dialogueIds) ?DialogueService.instance.byId(id)];
  }

  /// 레벨의 편을 모두 통과했나.
  bool levelDone(String level) {
    final l = levelList(level);
    return l.isNotEmpty && l.every((d) => state.passedDialogues.contains(d.id));
  }

  /// 다음 레벨(편이 있는 것), 없으면 null.
  String? nextLevel(String level) {
    final lv = levels;
    final i = lv.indexOf(level);
    return (i >= 0 && i + 1 < lv.length) ? lv[i + 1] : null;
  }

  Future<void> startCourse(List<String> ids) async {
    state.course = Course('c${now().millisecondsSinceEpoch}', ids);
    await save();
  }
}
