import '../core/ui_lang.dart';
import '../core/embed_env.dart';
import 'dart:convert';

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import '../core/prefs.dart';

import 'learner_prefs.dart';
import 'script_sync.dart';

/// 회화 리더(일본어앱 시안 02 「만화책 읽기형」)용 회화 모델 — 2026-11-02, 일본어앱 `dialogue_service.dart` 를 옮김.
///
/// 지금 데이터는 옛 `assets/data/dialogues/L1.json`(5편 × 8턴, 공용 키트 초안) 하나뿐이라 그것을 그대로 읽어 이 모양으로 바꾼다.
/// 회화 콘텐츠는 바꾸지 않는다(사용자 지시 2026-11-02 "회화는 아직 하지마") — 새 구조(R0~R4·주제별 편 파일)는 회화 작성이 풀리면.
/// 칸: tl = 독일어(옛 칸 이름 `es`), gloss = 문법 메모의 표제어 쪽(`du = 너(반말)` → `du`), rd = 한글 독음, ko = 한국어.
/// 문장 내용어 한 개: 표면형(문장 속 꼴)·기본형(사전형)·한글 독음.
class Lemma {
  final String surface, base, reading;
  const Lemma(this.surface, this.base, this.reading);
}

class DialogueTurn {
  final int num;
  final String speaker; // A·B
  final String tl;
  final String gloss;
  final String rd;
  final String ko;
  final String note;
  final List<String> tags;
  final String? art; // 장면 그림 URL(나중에 채움)
  final List<NounInfo> nouns; // 성 점·단어 시트(UX 시안 01 칸 1) — 데이터가 생기면 켜진다
  final String? register; // 이 턴부터 바뀌는 말투 du | Sie(UX 시안 01 칸 2)
  final List<Lemma> lemmas; // 문장 내용어(표면형·기본형·독음) — 단어장 연결(2026-11-04, tools/add_lemmas.py)
  const DialogueTurn({
    required this.num,
    required this.speaker,
    required this.tl,
    required this.gloss,
    required this.rd,
    required this.ko,
    required this.note,
    required this.tags,
    this.art,
    this.nouns = const [],
    this.register,
    this.lemmas = const [],
  });

  factory DialogueTurn.fromL1(Map<String, dynamic> j) => DialogueTurn(
        num: j['num'] as int? ?? 0,
        speaker: j['speaker'] as String? ?? 'A',
        tl: j['es'] as String? ?? '',
        gloss: j['gloss'] as String? ?? j['note'] as String? ?? '', // 옛 데이터는 단어 뜻이 문법 메모(`du = 너(반말)`)에 있다
        rd: j['rd'] as String? ?? '',
        ko: j['ko'] as String? ?? '',
        note: j['note'] as String? ?? '',
        tags: (j['tags'] as List?)?.cast<String>() ?? const [],
        art: j['art'] as String?,
        nouns: [for (final n in (j['nouns'] as List? ?? const [])) NounInfo.fromJson(n as Map<String, dynamic>)],
        register: j['register'] as String?,
        lemmas: [for (final l in (j['lemmas'] as List? ?? const [])) if (l is List && l.length >= 2) Lemma('${l[0]}', '${l[1]}', l.length > 2 ? '${l[2]}' : '')],
      );

  /// 그림 조회용 핵심 단어 후보: 문법 메모의 표제어(`Wort = 뜻` 의 왼쪽 낱말들).
  List<String> get pictureWords {
    final head = note.split('=').first;
    if (!note.contains('=')) return const [];
    return [for (final m in RegExp(r"[\p{L}]{2,}", unicode: true).allMatches(head)) m.group(0)!];
  }
}

/// 명사 한 개 — 성(der/die/das)·복수·복합어 분해·뜻. 턴의 `nouns: [{w, art, pl, parts, ko}]`.
class NounInfo {
  final String word; // 문장에 나온 꼴(Kaffee)
  final String article; // der | die | das
  final String plural; // die Kaffees (없으면 빈 값)
  final List<String> parts; // 복합명사 분해: ['der Apfel', 'der Kuchen']
  final String ko;
  const NounInfo({required this.word, required this.article, this.plural = '', this.parts = const [], this.ko = ''});

  factory NounInfo.fromJson(Map<String, dynamic> j) => NounInfo(
        word: j['w'] as String? ?? '',
        article: j['art'] as String? ?? '',
        plural: j['pl'] as String? ?? '',
        parts: (j['parts'] as List?)?.cast<String>() ?? const [],
        ko: j['ko'] as String? ?? '',
      );
}

class Dialogue {
  final String id;
  final String region; // 지금은 옛 레벨 이름(L1) 그대로 — R 재태그는 회화 작업 때
  final String topic; // 주제
  final String title;
  final String emoji;
  final String scene;
  final Map<String, String> speakers;
  final Map<String, String> genders;
  final List<String> expressions;
  final List<DialogueTurn> turns;
  final String? art;
  final String? register; // 편 처음 말투 du | Sie — 없으면 배지 없음

  /// 이용권 없이 열리는 편(편 파일의 `free`, tools/free_episodes_de.py). R0 전부 · R1 절반 · R2~R5 다섯 편씩 — 서버 원고로 바꿀 수 있다.
  final bool free;

  /// 묶음 이름(편 파일의 `series`, 서버 원고로 온다) — 「토크버스 필수 회화」 편은 회화 목록 맨 위 줄에 「★ 필수」 뱃지와 함께(12-14 uk).
  /// 편 id 는 코드에 두지 않는다 — 서버 원고에서 series 를 넣거나 빼면 빌드 없이 올라가고 내려간다.
  final String series;
  bool get essential => series.isNotEmpty;
  const Dialogue({
    required this.id,
    required this.region,
    required this.topic,
    required this.title,
    required this.emoji,
    required this.scene,
    required this.speakers,
    required this.genders,
    required this.expressions,
    required this.turns,
    this.art,
    this.register,
    this.free = false,
    this.series = '',
  });

  /// i 번째 턴(0부터)에서의 말투 — 편 처음 값에서 시작해 턴의 register 가 바꾼다.
  String? registerAt(int i) {
    var r = register;
    for (var k = 0; k <= i && k < turns.length; k++) {
      r = turns[k].register ?? r;
    }
    return r;
  }

  /// 화자 표시 이름. `{name}` 자리는 학습자 이름(없으면 「나」).
  String speakerName(String sp) {
    final raw = speakers[sp] ?? sp;
    if (raw.contains('{name}')) return LearnerPrefs.name.value.isNotEmpty ? LearnerPrefs.name.value : '나';
    return raw.replaceAll(RegExp(r'[{}]'), '');
  }

  /// 목소리 성별 — 지금 회화는 화자 이름·성별이 정해진 이야기(A 학습자 · B 레나 여)라 데이터의 성별을 따른다.
  String voiceGender(String sp) => genders[sp] ?? LearnerPrefs.voiceGender(sp);
}

class DialogueService {
  DialogueService._();
  static final DialogueService instance = DialogueService._();

  static const topics = ['survival', 'friends', 'love', 'life', 'travel', 'culture', 'work', 'study'];
  static const topicKo = {
    'survival': '서바이벌',
    'friends': '친구',
    'love': '사랑',
    'life': '생활',
    'travel': '여행',
    'culture': '문화',
    'work': '일',
    'study': '학업',
  };
  static const topicEmoji = {
    'survival': '🆘',
    'friends': '🤝',
    'love': '💘',
    'life': '🏠',
    'travel': '✈️',
    'culture': '🎬',
    'work': '💼',
    'study': '🎓',
  };
  static const levelKo = {'L1': '이야기', 'R0': '왕초보', 'R1': '초보', 'R2': '중급', 'R3': '고급', 'R4': '최상급', 'R5': '절벽 밖'};
  static const _prefLast = 'dialogue_last';

  final List<Dialogue> _all = [];
  String? _lastOpened;
  String? get lastOpenedId => _lastOpened;
  Future<void> setLastOpened(String id) async {
    _lastOpened = id;
    (await Prefs.getInstance()).setString(_prefLast, id);
  }

  /// 넓은 화면에서 탭 두 개가 동시에 불러도 한 번만 읽는다(플래그 방식은 경쟁으로 목록이 두 번 찼다).
  Future<void>? _loading;
  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    _lastOpened = (await Prefs.getInstance()).getString(_prefLast);
    final sync = ScriptSync.instance;
    await sync.init();
    final before = sync.rev;
    await _readAll();
    // 서버에 더 새 원고가 있으면 뒤에서 받아 다시 읽는다(없거나 실패하면 그대로) — 일본어앱 빌드 113 과 같은 꼴
    sync.refresh().then((changed) async {
      if (!changed && sync.rev == before) return; // 읽는 사이에 받기가 끝났을 수도 있다
      await _readAll();
      revision.value++;
    });
  }

  /// 원고가 서버 판으로 바뀌어 다시 읽힐 때마다 오른다.
  final ValueNotifier<int> revision = ValueNotifier(0);

  static String? _registerOf(String? r) => switch (r) {
        'casual' || 'chat' || 'du' => 'du',
        'polite' || 'Sie' => 'Sie',
        _ => null, // mixed 등 — 턴별 register 가 있으면 그것을 따른다
      };

  /// R0~R5 편(앱 안 + 서버에서 받은 새 편 − 서버에서 뺀 편, 각 파일은 덮어쓴 판 우선) + 옛 L1 초안.
  Future<void> _readAll() async {
    final next = <Dialogue>[];
    final sync = ScriptSync.instance;
    await sync.init();
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final pat = RegExp(r'^assets/data/dialogues/R[0-5]/[^/]+/[^/]+\.json$');
      final rels = <String>{
        for (final p in manifest.listAssets().map(stripAssetPrefix).where(pat.hasMatch)) p.substring('assets/data/'.length),
        ...sync.added.where((p) => pat.hasMatch('assets/data/$p')),
      }..removeAll(sync.removed);
      for (final rel in (rels.toList()..sort())) {
        try {
          final m = json.decode(await sync.load(rel)) as Map<String, dynamic>;
          final turns = ((m['turns'] as List?) ?? const []).map((t) => DialogueTurn.fromL1(t as Map<String, dynamic>)).toList();
          if (turns.isEmpty) continue;
          final sp = ((m['speakers'] as Map?) ?? const {}).map((k, v) => MapEntry('$k', '$v'));
          final gd = ((m['genders'] as Map?) ?? const {}).map((k, v) => MapEntry('$k', '$v'));
          next.add(Dialogue(
            id: m['id'] as String,
            region: m['region'] as String? ?? rel.split('/')[1],
            topic: m['island'] as String? ?? m['topic'] as String? ?? rel.split('/')[2],
            title: m['title'] as String? ?? m['id'] as String,
            emoji: m['emoji'] as String? ?? '💬',
            scene: m['scene'] as String? ?? '',
            speakers: sp,
            genders: gd,
            expressions: ((m['expressions'] as List?) ?? const []).map((e) => '$e').toList(),
            turns: turns,
            art: m['art'] as String?,
            register: _registerOf(m['register'] as String?),
            free: m['free'] == true,
            series: m['series'] as String? ?? '',
          ));
        } catch (_) {}
      }
    } catch (_) {}
    // 옛 L1 초안 5편은 회화 목록에서 뺐다(12-08 화면 리뷰). L1.json 은 이제 문장 연습용 묶음(무료 회화에서 뽑음)이라 여기 싣지 않는다.
    _all
      ..clear()
      ..addAll(next);
  }

  // ignore: unused_element
  Future<List<Dialogue>> _readL1() async {
    final out = <Dialogue>[];
    try {
      final j = json.decode(await rootBundle.loadString(assetPath('assets/data/dialogues/L1.json'))) as Map<String, dynamic>;
      final chars = (j['characters'] as Map<String, dynamic>? ?? const {});
      final names = chars.map((k, v) => MapEntry(k, ((v as Map)['name'] ?? k).toString()));
      final genders = chars.map((k, v) => MapEntry(k, ((v as Map)['gender'] ?? 'female').toString()));
      final level = j['level'] as String? ?? 'L1';
      for (final e in (j['episodes'] as List? ?? const [])) {
        final m = e as Map<String, dynamic>;
        final turns = ((m['turns'] as List?) ?? const []).map((t) => DialogueTurn.fromL1(t as Map<String, dynamic>)).toList();
        if (turns.isEmpty) continue;
        out.add(Dialogue(
          id: '${level}_${m['id']}',
          region: level,
          topic: 'love', // 옛 L1 = 언어교류 앱에서 시작하는 이야기(원칙: 기존 연애 서사는 love 주제)
          title: m['title'] as String? ?? m['id'] as String,
          emoji: m['emoji'] as String? ?? '💬',
          scene: m['scenario'] as String? ?? '',
          speakers: names,
          genders: genders,
          expressions: const [],
          turns: turns,
          register: m['register'] as String?,
        ));
      }
    } catch (_) {}
    return out;
  }

  /// 원고 한 편(JSON 맵) → Dialogue. 맞춤 회화(서버가 쓴 편)용 — 앱 안 편 읽기(_readAll)와 같은 칸을 읽는다.
  static Dialogue parse(Map<String, dynamic> m) => Dialogue(
        id: m['id'] as String,
        region: m['region'] as String? ?? 'R1',
        topic: m['island'] as String? ?? m['topic'] as String? ?? 'life',
        title: m['title'] as String? ?? m['id'] as String,
        emoji: m['emoji'] as String? ?? '💬',
        scene: m['scene'] as String? ?? '',
        speakers: ((m['speakers'] as Map?) ?? const {}).map((k, v) => MapEntry('$k', '$v')),
        genders: ((m['genders'] as Map?) ?? const {}).map((k, v) => MapEntry('$k', '$v')),
        expressions: ((m['expressions'] as List?) ?? const []).map((e) => '$e').toList(),
        turns: ((m['turns'] as List?) ?? const []).map((t) => DialogueTurn.fromL1(t as Map<String, dynamic>)).toList(),
        art: m['art'] as String?,
        register: _registerOf(m['register'] as String?),
        free: m['free'] == true,
        series: m['series'] as String? ?? '',
      );

  Dialogue? byId(String id) => _all.where((d) => d.id == id).firstOrNull;
  List<Dialogue> get all => List.unmodifiable(_all);
  List<String> get regions => _all.map((d) => d.region).toSet().toList();

  List<Dialogue> list({String? region, String? topic}) =>
      _all.where((d) => (region == null || d.region == region) && (topic == null || d.topic == topic)).toList();

  List<String> topicsOf(String region) {
    final has = _all.where((d) => d.region == region).map((d) => d.topic).toSet();
    return topics.where(has.contains).toList();
  }

  /// 「토크버스 필수 회화」 편 — 단계·편 id 순.
  List<Dialogue> get essentials => _all.where((d) => d.essential).toList()..sort((a, b) => '${a.region}${a.id}'.compareTo('${b.region}${b.id}'));

  int count(String region) => _all.where((d) => d.region == region).length;
}

const _sceneNames = {'Lena': '레나', 'Mia': '미아', 'Jonas': '요나스', 'Felix': '펠릭스', 'Frau Becker': '베커 씨', 'Herr Becker': '베커 씨', 'Herr Wagner': '바그너 씨'};
final _sceneNameRe = RegExp('(${_sceneNames.keys.join('|')}) (?=(?:에게|한테|하고|랑|와|과|가|이|는|은|를|을|의|에|도|께)(?![가-힣]))');

/// 장면 설명을 화면에 낼 때 — 화면 언어로 옮긴다. 원고가 「나」로 쓰여 있다(12-08 화면 리뷰: 「학습자」→「나」, 번역은 2인칭).
/// 한국어 화면에서는 로마자 이름을 한글로 바꿔 조사에 붙인다(「Lena 와」→「레나와」, 12-09). 원고 글자는 번역 열쇠라 그대로 둔다.
String sceneText(String s) => UiLang.code != 'ko'
    ? UiLang.tr(s)
    : s.replaceAllMapped(_sceneNameRe, (m) => _sceneNames[m.group(1)]!).replaceAllMapped(RegExp(_sceneNames.keys.join('|')), (m) => _sceneNames[m.group(0)]!);
