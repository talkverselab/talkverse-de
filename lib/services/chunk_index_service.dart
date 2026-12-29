import 'package:flutter/foundation.dart' show visibleForTesting;

import '../data/entitlement.dart';
import '../embed.dart';
import '../screens/episode_screen.dart';
import '../screens/grammar_lesson_screen.dart';
import 'curriculum_service.dart';
import 'speak_match.dart';
import '../core/l10n.dart';

/// 검색 대상 문장 — 회화 턴 + 문법 예문.
class IndexedSentence {
  final String tl; // 대상어
  final String rd; // 한글 독음
  final String ko; // 뜻
  final String source; // '회화 · 제목' | '문법 · 강의'
  final String gender; // TTS 음성
  final int step; // 문법 예문이면 문법 목록에서 몇 번째 스텝인지(0부터), 회화 문장은 -1
  const IndexedSentence(this.tl, this.rd, this.ko, this.source, this.gender, {this.step = -1});

  /// 지금 보여도 되는 문장인가 — 잠긴 문법 스텝의 예문은 이용권이 있을 때만(문법 목록의 자물쇠와 같은 규칙, 12-29).
  /// 회화 문장은 모두 무료 편의 것이다(test/card_lock_test.dart 가 지킨다).
  bool get open => step < 0 || Entitlement.premium || step < CurriculumService.instance.freeSteps;
}

/// 청크 = 단어 1개 또는 이어진 단어 2~3개. 검색어가 들어간 청크별로 문장을 모은다.
class ChunkHit {
  final String chunk;
  final List<IndexedSentence> sentences;
  const ChunkHit(this.chunk, this.sentences);
}

/// 전 문장 청크 역인덱스 (언어 중립 — 띄어쓰기 단위).
class ChunkIndexService {
  ChunkIndexService._();
  static final ChunkIndexService instance = ChunkIndexService._();

  final List<IndexedSentence> _all = [];
  final Map<String, Set<int>> _index = {}; // 정규화 청크 → 문장 번호
  final Map<String, Map<String, int>> _surface = {}; // 정규화 청크 → 원형 빈도
  bool _loaded = false;

  List<IndexedSentence> get all => _all;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    await EpisodeCatalog.instance.ensureLoaded();
    await CurriculumService.instance.ensureLoaded(); // 문법 무료 스텝 수
    final titles = {
      for (final m in EpisodeCatalog.instance.all) '${m.level}/${m.id}': m.title,
    };
    final turns = await appDb.select(appDb.turns).get();
    for (final t in turns) {
      _add(IndexedSentence(
        t.es,
        t.rd ?? '',
        t.ko ?? '',
        trf('회화 · {0}', [titles['${t.level}/${t.episodeId}'] ?? t.level]),
        EpisodeCatalog.instance.speaker(t.level, t.speaker).gender,
      ));
    }
    for (final (i, l) in (await GrammarLesson.loadAll()).indexed) {
      for (final p in l.patterns) {
        for (final ex in (p['examples'] as List? ?? const []).whereType<Map>()) {
          final tl = '${ex['tl'] ?? ''}';
          if (tl.isEmpty) continue;
          _add(IndexedSentence(tl, '${ex['rd'] ?? ''}', '${ex['ko'] ?? ''}',
              trf('문법 · {0}', [l.title]), 'female', step: i));
        }
      }
    }
    _loaded = true;
  }

  static final _wordRe = RegExp(r"[\p{L}\p{M}\p{N}'’-]+", unicode: true);

  void _add(IndexedSentence s) {
    final idx = _all.length;
    _all.add(s);
    final raw = _wordRe.allMatches(s.tl).map((m) => m.group(0)!).toList();
    for (var n = 1; n <= 3; n++) {
      for (var i = 0; i + n <= raw.length; i++) {
        final surface = raw.sublist(i, i + n).join(' ');
        final key = _norm(surface);
        if (key.isEmpty) continue;
        _index.putIfAbsent(key, () => {}).add(idx);
        final sf = _surface.putIfAbsent(key, () => {});
        sf[surface] = (sf[surface] ?? 0) + 1;
      }
    }
  }

  static String _norm(String s) => SpeakMatch.words(s).join(' ');

  static bool _hasHangul(String s) => RegExp(r'[가-힣]').hasMatch(s);

  /// 시험용 — DB 없이 문장을 넣는다.
  @visibleForTesting
  void debugFill(List<IndexedSentence> list) {
    _all.clear();
    _index.clear();
    _surface.clear();
    list.forEach(_add);
    _loaded = true;
  }

  String _display(String key) {
    final sf = _surface[key];
    if (sf == null || sf.isEmpty) return key;
    return (sf.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
  }

  /// 이 청크가 든 문장 가운데 지금 보여도 되는 것.
  List<IndexedSentence> _open(String key) => [for (final i in _index[key]!) if (_all[i].open) _all[i]];

  /// 자주 나오는 단어 (검색 전 추천 칩).
  List<String> topWords(int n) {
    final singles = [
      for (final e in _index.entries)
        if (!e.key.contains(' ') && e.key.length > 1)
          if (_open(e.key).length case final c when c > 0) (e.key, c),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final e in singles.take(n)) _display(e.$1)];
  }

  List<ChunkHit> search(String query) {
    final q = query.trim();
    if (q.isEmpty) return const [];
    // 한글 → 뜻·독음에서 찾는다.
    if (_hasHangul(q)) {
      final hits = [
        for (final s in _all)
          if (s.open && (s.ko.contains(q) || s.rd.contains(q))) s,
      ];
      return hits.isEmpty ? const [] : [ChunkHit(q, hits)];
    }
    // 다른 화면 언어 — 화면에 보이는 뜻(옮긴 글)에서도 찾는다. 로마자는 두 글자부터.
    final lq = q.toLowerCase();
    final meant = UiLang.code == 'ko' || (lq.length < 2 && RegExp(r'^[\x00-\u024F]+$').hasMatch(lq))
        ? const <IndexedSentence>[]
        : [for (final s in _all) if (s.open && s.ko.isNotEmpty && UiLang.tr(s.ko).toLowerCase().contains(lq)) s];
    final byMeaning = [if (meant.isNotEmpty) ChunkHit(q, meant)];
    final nq = _norm(q);
    if (nq.isEmpty) return byMeaning;
    final found = {
      for (final k in _index.keys)
        if (k.contains(nq))
          if (_open(k) case final list when list.isNotEmpty) k: list,
    };
    final keys = found.keys.toList()
      ..sort((a, b) {
        final ea = a == nq ? 0 : (a.startsWith(nq) ? 1 : 2);
        final eb = b == nq ? 0 : (b.startsWith(nq) ? 1 : 2);
        if (ea != eb) return ea.compareTo(eb);
        final c = found[b]!.length.compareTo(found[a]!.length);
        return c != 0 ? c : a.length.compareTo(b.length);
      });
    final german = [
      for (final k in keys.take(40))
        ChunkHit(_display(k), found[k]!),
    ];
    // 독일어 낱말이 딱 맞으면 그것이 먼저, 뜻은 그다음. 딱 맞는 독일어가 없으면 뜻이 먼저.
    final at = keys.isNotEmpty && keys.first == nq ? 1 : 0;
    return [...german.take(at), ...byMeaning, ...german.skip(at)];
  }
}
