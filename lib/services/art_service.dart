import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;
import '../core/prefs.dart';

import 'content_sync.dart';
import 'learner_prefs.dart';
import 'word_service.dart';

/// 단어 그림(talkverse.uk 공용 그림 저장소) — 2026-11-03.
///
/// talkverse.uk 세션이 Cloudflare 에 올린 공개 API(인증 없음):
/// - 목록 `GET https://auth.talkverse.uk/art/de/manifest?level=R1` (level 생략 = 전체)
///   → `{lang, level, count, base, items:[{id, rank, level, word, reading, ko, en, pos, key_1024, key_512}]}`
/// - 그림 = `base + key` (512·1024 webp, 1년 캐시). 독일어 세트는 아직 0장 — 없으면 이모지 카드(일본어앱에서 옮김, 2026-11-02).
/// 매니페스트는 SharedPreferences 에 하루 캐시하고, 없으면 그림 없이 카드가 그대로 나온다(실패해도 화면은 멀쩡해야 한다).
class ArtService {
  ArtService._();
  static final ArtService instance = ArtService._();

  static const manifestUrl = 'https://auth.talkverse.uk/art/de/manifest';
  /// 회화 장면 컷(uk 세션 2026-11-02 개통): `GET …/art/de/scene/manifest?episode=<편id>` → items[{episode,cut,key_1168,key_584,w,h}], 그림 = base+key.
  /// 컷 번호는 1부터, 어느 줄에 어느 컷인지는 [cutNo]. 그림에는 말풍선·글자가 없고 앱이 얹는다.
  static const sceneManifestUrl = 'https://auth.talkverse.uk/art/de/scene/manifest';
  final Map<String, Map<int, String>> _scene = {}; // 편id → {컷번호 → URL(584폭)}
  final Map<String, Future<void>> _sceneLoading = {};
  static const _prefKey = 'art_manifest_de_v1';
  static const _prefAt = 'art_manifest_de_at';
  static const _ttl = Duration(hours: 24);

  String _base = '';
  final Map<String, String> _byWord = {}; // word → key_512
  /// 같은 말인데 그림 목록과 단어표의 첫 글자만 다른 것. 독일어는 대소문자로 낱말이 갈리므로(weg 떠나서 / Weg 길) 여기 적은 것만 맞춘다.
  static const _sameWord = {'Okay': 'okay', 'moin': 'Moin'};
  Future<void>? _loading;
  bool get isLoaded => _byWord.isNotEmpty;

  /// 단어(표제어)로 512px 그림 주소. 낱말이 정확히 맞을 때만 — 없으면 null.
  /// 순위로는 찾지 않는다: 그림 목록의 순위가 단어표와 달라 남의 그림이 붙는다(uk 12-26).
  Future<String?> urlFor(String word) async {
    await _ensure();
    return urlForSync(word);
  }

  static final _sentenceStart = RegExp(r'(^|[.!?…:])[^\p{L}0-9,;]*$', unicode: true);

  /// 문장 안에 들어 있는 그림 단어(2자 이상) 중 가장 긴 것의 그림. 새 단어·핵심 표현에 그림이 없을 때의 보조(2026-11-02 — 초보 턴 24%→54% 에 그림).
  Future<MapEntry<String, String>?> urlInText(String text) async {
    await _ensure();
    if (_base.isEmpty || text.isEmpty) return null;
    await WordService.instance.ensureLoaded();
    final found = <String>{};
    // 낱말 단위로, 적힌 대소문자 그대로 견준다(Morgen 아침 ≠ morgen 내일 · Sie 당신 ≠ sie 그녀).
    // 문장 첫말은 무엇이든 대문자라 소문자로도 찾되, 대소문자로 뜻이 갈리는 말이면 알 수 없으니 그림을 붙이지 않는다.
    for (final m in RegExp(r"[\p{L}0-9][\p{L}0-9'-]*", unicode: true).allMatches(text)) {
      final w = m[0]!;
      final first = w[0] != w[0].toLowerCase() && _sentenceStart.hasMatch(text.substring(0, m.start));
      if (!first) {
        found.add(w);
      } else if (w != 'Sie' && !WordService.instance.differsByCase(w)) {
        found.add(w);
        found.add(w[0].toLowerCase() + w.substring(1));
      }
    }
    // 가장 긴 것, 길이가 같으면 그림 목록에서 앞선 것
    String? best;
    for (final w in _byWord.keys) {
      if (w.length >= 2 && found.contains(w) && (best == null || w.length > best.length)) best = w;
    }
    if (best == null) return null;
    final key = _byWord[best]!;
    return MapEntry(best, _base.endsWith('/') ? '$_base$key' : '$_base/$key');
  }

  /// 줄 [turnNum](1부터) · 전체 [total] 줄에 보일 컷 번호. 대사를 그 편의 컷 수로 고르게 나눈다(uk 공용 규칙 12-26):
  /// 줄 i(0부터)·N줄·C장(가장 큰 컷 번호) → i×C÷N+1. 두 줄에 한 컷씩 넘기면 9줄부터는 마지막 컷이 먼저 나와 버린다.
  /// 그 번호의 그림이 빠졌으면 가장 가까운 컷(같은 거리면 앞 컷). 컷이 없으면 null.
  static int? cutNo(Iterable<int> cuts, int turnNum, int total) {
    if (cuts.isEmpty) return null;
    final sorted = cuts.toList()..sort();
    final last = sorted.last;
    final n = total > 0 ? ((turnNum - 1) * last ~/ total + 1).clamp(1, last) : 1;
    return sorted.reduce((a, b) => (a - n).abs() <= (b - n).abs() ? a : b);
  }

  /// 편의 장면 컷 URL([turnNum] = 1부터, [total] = 그 편의 줄 수). 없으면 null. 편당 한 번만 받아 둔다(실패해도 조용히 null).
  Future<String?> sceneCut(String episodeId, int turnNum, {required int total, bool large = false}) async {
    // 학습자가 여자로 설정돼 있으면 여자판 컷(편id + '_f')을 먼저 — 없으면 기본 컷(2026-11-04)
    if (LearnerPrefs.gender.value == 'female') {
      final f = await _sceneCuts('${episodeId}_f', large: large);
      if (f.isNotEmpty) return f[cutNo(f.keys, turnNum, total)]; // 여자판은 여자판의 컷 수로 센다
    }
    final cuts = await _sceneCuts(episodeId, large: large);
    return cuts[cutNo(cuts.keys, turnNum, total)];
  }

  Future<Map<int, String>> _sceneCuts(String episodeId, {bool large = false}) async {
    final key = '$episodeId${large ? ':L' : ''}';
    if (_scene.containsKey(key)) return _scene[key]!;
    // 시작 때 받아 둔 전체 장면 매니페스트(ContentSync) — 편마다 네트워크를 타지 않는다(2026-11-04)
    final idx = ContentSync.instance.sceneIndex[episodeId];
    if (idx != null && idx.isNotEmpty) {
      final b = ContentSync.instance.base;
      return _scene[key] = {for (final e in idx.entries) e.key: '$b/${e.value}'};
    }
    await (_sceneLoading[key] ??= () async {
      final out = <int, String>{};
      try {
        final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
        final req = await client.getUrl(Uri.parse('$sceneManifestUrl?episode=${Uri.encodeQueryComponent(episodeId)}'));
        req.headers.set(HttpHeaders.userAgentHeader, 'talkverse-de/0.1');
        final res = await req.close().timeout(const Duration(seconds: 12));
        if (res.statusCode == 200) {
          final j = json.decode(await res.transform(utf8.decoder).join()) as Map<String, dynamic>;
          final base = (j['base'] as String? ?? '').replaceAll(RegExp(r'/$'), '');
          for (final it in (j['items'] as List? ?? const [])) {
            final m = it as Map<String, dynamic>;
            final k = (large ? m['key_1168'] : m['key_584']) as String? ?? m['key_1168'] as String?;
            final cut = m['cut'];
            if (k != null && cut is int && base.isNotEmpty) out[cut] = '$base/$k';
          }
        }
        client.close();
      } catch (e) {
        debugPrint('ArtService: scene manifest 실패 $episodeId $e');
      }
      _scene[key] = out;
    }());
    return _scene[key] ?? const {};
  }

  /// 로드 없이 즉시 조회(이미 받아 둔 경우만).
  String? urlForSync(String word) {
    final key = _byWord[word] ?? _byWord[_sameWord[word]];
    if (key == null || _base.isEmpty) return null;
    return _base.endsWith('/') ? '$_base$key' : '$_base/$key';
  }

  Future<void> _ensure() => _loading ??= _load();

  Future<void> _load() async {
    final prefs = await Prefs.getInstance();
    final at = prefs.getInt(_prefAt) ?? 0;
    final cached = prefs.getString(_prefKey);
    final fresh = DateTime.now().millisecondsSinceEpoch - at < _ttl.inMilliseconds;
    if (cached != null && fresh && _apply(cached)) return;
    try {
      final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
      final req = await client.getUrl(Uri.parse(manifestUrl));
      final res = await req.close().timeout(const Duration(seconds: 12));
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        if (_apply(body)) {
          await prefs.setString(_prefKey, body);
          await prefs.setInt(_prefAt, DateTime.now().millisecondsSinceEpoch);
          client.close();
          return;
        }
      }
      client.close();
    } catch (e) {
      debugPrint('ArtService: manifest 실패 $e');
    }
    if (cached != null) _apply(cached); // 오래된 캐시라도 쓴다
  }

  /// 시험용 — 그림 목록을 바로 넣는다.
  @visibleForTesting
  void setForTest(String manifest) {
    _apply(manifest);
    _loading = Future.value();
  }

  bool _apply(String body) {
    try {
      final j = json.decode(body) as Map<String, dynamic>;
      final base = j['base'] as String? ?? '';
      final items = j['items'] as List<dynamic>? ?? const [];
      if (base.isEmpty || items.isEmpty) return false;
      _base = base;
      _byWord.clear();
      for (final it in items) {
        final m = it as Map<String, dynamic>;
        final key = m['key_512'] as String? ?? m['key_1024'] as String?;
        if (key == null) continue;
        final w = m['word'] as String?;
        if (w != null && w.isNotEmpty) _byWord[w] = key;
      }
      return _byWord.isNotEmpty;
    } catch (e) {
      debugPrint('ArtService: manifest 파싱 실패 $e');
      return false;
    }
  }
}
