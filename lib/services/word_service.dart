import '../core/cliff.dart';
import '../core/embed_env.dart';
import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:flutter/services.dart' show rootBundle;

/// 단어장 항목 — 절벽 단어 목록(`assets/data/freq/lang_de_top.csv`, 학습범위 2,504위 — tools/freq/app_wordlist_de.py 의 출력) + 여행 단어(`vocab/travel_words.json`).
class WordEntry {
  final String word; // 기본형(명사는 대문자)
  final String reading; // 한글 독음
  final String ko;
  final String en;
  final String pos; // noun-m/f/n/pl · verb · adj · adv …
  final String level; // 내부 키 R1~R6(화면 L0~L4 — cliffLabel) · X(학습범위 밖) · 여행 단어는 빈 값
  final int rank; // 절벽 순위, 여행 단어는 0
  const WordEntry({required this.word, required this.reading, required this.ko, this.en = '', this.pos = '', this.level = '', this.rank = 0});

  /// 명사면 관사(der/die/das), 아니면 빈 값.
  String get article => switch (pos) { 'noun-m' => 'der', 'noun-f' => 'die', 'noun-n' => 'das', 'noun-pl' => 'die', _ => '' };
  String get gloss => ko;
}

/// 단어장(앱 번들) — 문장 레마 칩이 기본형으로 찾는다(사용자 지시 2026-11-04 "문장 레마별로 단어장이랑 연결").
/// DB 가 아니라 번들 CSV 를 한 번 읽어 메모리에 둔다.
/// CSV 의 `ex`(가르치지 않는 까닭: 활용형·감탄음·음향 자막·비속어 등)가 있는 줄은 싣지 않는다 — 단어 화면·퀴즈·낱말 풀이 어디에도 나오지 않는다.
class WordService {
  WordService._();
  static final WordService instance = WordService._();

  final Map<String, WordEntry> _byKey = {}; // 소문자 기본형 → 항목
  final Map<String, WordEntry> _exact = {}; // 글자 그대로 → 항목(Laden 가게 · laden 싣다)
  final Set<String> _caseTwins = {}; // 대소문자만 다른 낱말이 둘 다 있는 것(소문자로)
  final List<WordEntry> _ranked = []; // 절벽 단어(학습범위 안, 순위순) — 대소문자만 다른 낱말(Essen·essen)도 둘 다
  Future<void>? _loading;
  bool get isLoaded => _byKey.isNotEmpty;

  Future<void> ensureLoaded() => _loading ??= _load();

  Future<void> _load() async {
    try {
      final raw = await rootBundle.loadString(assetPath('assets/data/freq/lang_de_top.csv'));
      final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false).convert(raw);
      // header: rank,word,reading,ko,en,pos,level,picturable,ex
      for (var i = 1; i < rows.length; i++) {
        final r = rows[i];
        if (r.length < 7) continue;
        final w = '${r[1]}'.trim();
        if (w.isEmpty) continue;
        if (r.length > 8 && '${r[8]}'.trim().isNotEmpty) continue; // 가르치지 않는 낱말
        final e = WordEntry(word: w, reading: '${r[2]}', ko: '${r[3]}', en: '${r[4]}', pos: '${r[5]}', level: '${r[6]}', rank: int.tryParse('${r[0]}') ?? 0);
        _exact.putIfAbsent(w, () => e);
        if (_byKey.putIfAbsent(w.toLowerCase(), () => e).word != w) _caseTwins.add(w.toLowerCase());
        if (e.rank > 0 && e.level != kOutOfRange) _ranked.add(e);
      }
      _ranked.sort((a, b) => a.rank.compareTo(b.rank));
    } catch (_) {}
    try {
      final j = json.decode(await rootBundle.loadString(assetPath('assets/data/vocab/travel_words.json'))) as Map<String, dynamic>;
      for (final t in (j['themes'] as List? ?? const [])) {
        for (final s in ((t as Map)['sections'] as List? ?? const [])) {
          for (final w in ((s as Map)['words'] as List? ?? const [])) {
            final m = w as Map;
            final tx = '${m['tx'] ?? ''}'.trim();
            if (tx.isEmpty) continue;
            final e = WordEntry(word: tx, reading: '${m['rd'] ?? ''}', ko: '${m['ko'] ?? ''}');
            _exact.putIfAbsent(tx, () => e);
            _byKey.putIfAbsent(tx.toLowerCase(), () => e);
          }
        }
      }
    } catch (_) {}
  }

  /// 기본형(글자 그대로 먼저, 없으면 대소문자 무관)으로 단어장 항목 찾기 — 문장 레마 칩용. 반환: 기본형 → 항목.
  Future<Map<String, WordEntry>> byLemmas(Iterable<String> bases) async {
    await ensureLoaded();
    final out = <String, WordEntry>{};
    for (final b in bases) {
      if (b.isEmpty) continue;
      final e = lookup(b);
      if (e != null) out[b] = e;
    }
    return out;
  }

  /// 대소문자만 다른 두 낱말이 다 있는 말인가(Weg 길 · weg 떠나서).
  bool differsByCase(String word) => _caseTwins.contains(word.toLowerCase());

  WordEntry? lookup(String word) => _exact[word] ?? _byKey[word.toLowerCase()];

  /// 모든 항목(절벽 단어 + 여행 단어) — 단어 복습 퀴즈용. 불러온 뒤에 쓴다.
  List<WordEntry> get all => _byKey.values.toList();

  /// 절벽 단어(학습범위 1~2,504위 중 가르치는 낱말) — 순위 순. 불러온 뒤에 쓴다.
  List<WordEntry> get ranked => List.unmodifiable(_ranked);
}
