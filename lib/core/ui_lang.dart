import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

import '../services/script_sync.dart';
import 'prefs.dart';

/// 화면 언어(설명 언어) — 출시 43개국에서 쓰는 말 가운데 고른다(사용자 지시 2026-12-03, 기준 = 베트남어앱).
/// 처음 켤 때 고르고 프로필에서 바꾼다. 원문은 한국어이고, 번역 묶음 `i18n/<코드>.json` 이
/// 「한국어 문장 → 그 언어 문장」 표다. 묶음은 서버 원고(ScriptSync)로도 받아 빌드 없이 고칠 수 있다.
/// 묶음에 없는 문장은 한국어 그대로 나온다. 이 앱이 가르치는 독일어는 목록에 없다(대신 베트남어).
/// 학습 자료의 한국어 뜻풀이(회화 뜻·낱말 뜻·문법 설명)는 따로 묶은 `i18n_content/<코드>.json` 을
/// 고른 언어 것과 영어 것만 서버에서 받아 같은 표에 얹는다([ScriptSync.refreshContent]) — 화면은 [tr] 로 찾는다.
/// 고른 언어 뜻풀이에 없는 문장은 영어 뜻풀이로, 그것도 없으면 한국어 그대로 나온다.
/// 한국어가 아닌 화면에서는 독일어의 한글 독음을 보이지 않는다([showsKoReading]).
class UiLang {
  UiLang._();

  /// (코드, 그 언어로 쓴 이름, 한국어 이름)
  static const langs = <(String, String, String)>[
    ('ko', '한국어', '한국어'),
    ('en', 'English', '영어'),
    ('ja', '日本語', '일본어'),
    ('zh-Hant', '繁體中文', '중국어 번체'),
    ('th', 'ไทย', '태국어'),
    ('vi', 'Tiếng Việt', '베트남어'),
    ('id', 'Bahasa Indonesia', '인도네시아어'),
    ('ms', 'Bahasa Melayu', '말레이어'),
    ('fil', 'Filipino', '필리핀어'),
    ('my', 'မြန်မာ', '미얀마어'),
    ('km', 'ខ្មែរ', '크메르어'),
    ('lo', 'ລາວ', '라오어'),
    ('hi', 'हिन्दी', '힌디어'),
    ('uz', 'Oʻzbekcha', '우즈베크어'),
    ('kk', 'Қазақша', '카자흐어'),
    ('mn', 'Монгол', '몽골어'),
    ('es', 'Español', '스페인어'),
    ('pt', 'Português', '포르투갈어'),
    ('fr', 'Français', '프랑스어'),
    ('it', 'Italiano', '이탈리아어'),
    ('nl', 'Nederlands', '네덜란드어'),
  ];

  static String code = 'ko';
  static bool chosen = false;

  /// 바뀌면 앱 전체를 다시 그린다(embed.dart 가 듣는다).
  static final ValueNotifier<String> notifier = ValueNotifier<String>('ko');

  /// 저장 키(Prefs 가 `de_` 를 붙인다 → `de_ui_lang`).
  static const _key = 'ui_lang';

  /// 옛 표시 언어 키(한국어/English/日本語/中文 돌려 고르기, 2026-09-12) — 읽기만 하고 지우지 않는다.
  static const _oldKey = 'app_lang';
  static const _oldMap = {'ko': 'ko', 'en': 'en', 'ja': 'ja', 'zh': 'zh-Hant'};

  static Map<String, String> _s = const {};
  static List<(RegExp, String)> _t = const [];
  static Map<String, String> _cf = const {}; // 영어 묶음의 낱말 뜻 — 고른 언어 번역이 전혀 없을 때만 쓴다
  static Map<String, String> _c = const {}; // 화면 문구와 한국어가 겹치는 낱말 뜻(「나」= Me / I, 「금」= Fri / gold)
  static final Map<String, String> _memo = {};
  static final _hangul = RegExp('[가-힣]');
  static final _lead = RegExp(r'^([^\p{L}\p{N}]+)(\p{L}[\s\S]*)$', unicode: true);

  /// 한글 독음(독일어 발음을 한글로 적은 것)을 보일 화면 언어인가 — 한국어 화면에서만. 한글을 못 읽는 사람에게는 뜻 없는 글자다.
  static bool get showsKoReading => code == 'ko';

  static String nameOf(String c) => langs.firstWhere((l) => l.$1 == c, orElse: () => langs.first).$2;

  static Future<void> init() async {
    final p = await Prefs.getInstance();
    var c = p.getString(_key);
    if (c == null) {
      // 옛 설정을 고른 적이 있으면 같은 말로 이어 간다(옛 中文 = 간체 화면 → 번체 繁體中文)
      final old = _oldMap[p.getString(_oldKey)];
      if (old != null) {
        c = old;
        await p.setString(_key, old);
      }
    }
    chosen = c != null;
    // 아직 안 골랐으면 기기 언어로 짐작해 둔다 — 첫 실행의 내려받기 화면이 언어 고르기보다 먼저 나온다(12-25, vi 와 같음).
    // chosen 은 false 그대로라 고르기 화면은 나온다.
    final use = c ?? guess();
    _want = langs.any((l) => l.$1 == use) ? use : 'ko';
    await _load();
    notifier.value = code;
  }

  /// 기기 언어에서 짐작한 첫 제안.
  static String guess([Locale? device]) {
    final l = device ?? PlatformDispatcher.instance.locale;
    if (l.languageCode == 'zh') return 'zh-Hant';
    if (l.languageCode == 'tl') return 'fil';
    return langs.any((x) => x.$1 == l.languageCode) ? l.languageCode : 'en';
  }

  static Future<void> set(String c) async {
    _want = c;
    chosen = true;
    final p = await Prefs.getInstance();
    await p.setString(_key, c);
    await _load();
    notifier.value = code;
  }

  /// 서버 원고를 새로 받은 뒤 번역 묶음을 다시 읽고, 떠 있는 화면을 다시 그린다.
  static Future<void> reload() async {
    await _load(fetch: false);
    contentRev.value++;
  }

  /// 고른 언어 — [code] 는 그 언어의 표를 다 읽은 뒤에 표와 함께 바뀐다(읽는 동안 화면에 한국어가 비치지 않게, 12-25).
  static String _want = 'ko';

  static Future<void> _load({bool fetch = true}) async {
    final c = _want;
    if (c == 'ko') {
      code = c;
      _memo.clear();
      _s = const {};
      _t = const [];
      _c = _cf = const {};
      return;
    }
    // 화면 문구 묶음(앱 안 + 서버 원고) → 그 위에 학습 자료 뜻풀이 묶음(기기에 받아 둔 것, 고른 언어 것 → 없는 문장은 영어 것)
    String? ui, content, en;
    try {
      ui = await ScriptSync.instance.load('i18n/$c.json');
    } catch (_) {/* 묶음이 없으면 한국어 그대로 */}
    content = await ScriptSync.instance.loadContent(c);
    if (c != 'en') en = await ScriptSync.instance.loadContent('en');
    if (c != _want) return; // 읽는 사이에 언어를 바꿨다
    code = c;
    useBundle(ui ?? '{}', content: content, fallback: en);
    if (fetch) _fetchContent(c).ignore();
  }

  /// 뜻풀이 묶음(고른 언어 것 + 영어 것)을 서버에서 확인해 새것이면 받아 둔다 — 아직 그 언어를 쓰고 있으면 바로 표에 얹어 다음에 그리는 화면부터 쓴다.
  /// 뜻풀이 묶음을 새로 받아 얹을 때마다 오른다 — 앱 뿌리가 듣고 다시 그린다.
  static final contentRev = ValueNotifier<int>(0);

  static Future<void> _fetchContent(String c) async {
    var fresh = false;
    for (final x in {c, 'en'}) {
      try {
        if (await ScriptSync.instance.refreshContent(x)) fresh = true;
      } catch (_) {/* 없거나 끊기면 다음에 */}
    }
    if (fresh && c == _want) {
      await _load(fetch: false);
      contentRev.value++; // 떠 있는 화면(홈 카드 제목 등)을 새 뜻풀이로 다시 그리게(12-09)
    }
  }

  /// 번역 묶음 글 `{"s": {한국어: 번역}, "t": [[한국어 틀, 번역 틀]]}` 을 지금 표로 쓴다.
  /// [content] = 학습 자료 뜻풀이 묶음(같은 형식) — 화면 문구에 없는 키만 얹는다(화면 문구가 이긴다). 깨졌으면 버린다.
  /// [fallback] = 영어 뜻풀이 묶음 — 화면 문구에도 고른 언어 뜻풀이에도 없는 키만 얹는다.
  @visibleForTesting
  static void useBundle(String text, {String? content, String? fallback}) {
    final s = <String, String>{};
    final t = <(RegExp, String)>[];
    final c = <String, String>{}, cf = <String, String>{};
    void add(String text, [bool en = false]) {
      final j = json.decode(text) as Map<String, dynamic>;
      (j['s'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
        if (v is String && v.isNotEmpty) s.putIfAbsent(k, () => v);
      });
      (j['c'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
        if (v is String && v.isNotEmpty) (en ? cf : c).putIfAbsent(k, () => v);
      });
      for (final e in (j['t'] as List? ?? const [])) {
        final ko = e[0] as String, tr = e[1] as String;
        if (tr.isEmpty) continue;
        // 「$n편 남음」처럼 이미 값이 채워져 오는 문장용: 「{0}편 남음」 → ^(.+?)편 남음$
        final parts = ko.split(RegExp(r'\{\d+\}'));
        final order = RegExp(r'\{(\d+)\}').allMatches(ko).map((m) => m[1]!).toList();
        final re = RegExp('^${parts.map(RegExp.escape).join('(.+?)')}\$', dotAll: true);
        var out = tr;
        for (var i = 0; i < order.length; i++) {
          out = out.replaceAll('{${order[i]}}', '\u0001$i\u0002');
        }
        t.add((re, out));
      }
    }

    add(text);
    for (final (i, extra) in [content, fallback].indexed) {
      if (extra == null) continue;
      try {
        add(extra, i == 1);
      } catch (_) {}
    }
    _memo.clear();
    _s = s;
    _t = t;
    _c = c;
    _cf = cf;
  }

  /// 시험용 — 저장·묶음 없이 언어만 바꾼다.
  @visibleForTesting
  static void debugSet(String c, {String? bundle, String? content, String? fallback}) {
    code = _want = c;
    _memo.clear();
    _s = const {};
    _t = const [];
    _c = _cf = const {};
    if (bundle != null || content != null || fallback != null) useBundle(bundle ?? '{}', content: content, fallback: fallback);
  }

  static final _article = RegExp(r'^(der|die|das) ');

  /// 낱말 뜻(학습 자료)을 고른 화면 언어로 — 같은 한국어가 화면 문구에도 있으면(「나」·「금」) 학습 자료 쪽 번역을 쓴다.
  /// [word] = 배우는 말 낱말 — 한국어 뜻이 같은 다른 낱말(차 = Wagen·Tee)을 가려 찾는다(묶음 c 의 「낱말<탭>뜻」).
  /// 여행 단어처럼 관사가 붙은 말(der Tee)은 관사를 떼고 찾는다.
  static String trWord(String ko, [String? word]) {
    if (code == 'ko') return ko;
    final k = ko.trim(), wk = word == null ? null : '${word.replaceFirst(_article, '')}\t$k';
    final own = (wk == null ? null : _c[wk]) ?? _c[ko] ?? _c[k];
    if (own != null) return own;
    // 고른 언어의 번역이 어디에도 없을 때만 영어 낱말 뜻 — 먼저 보면 제 번역이 있는데도 영어가 나온다(12-26)
    if (!_s.containsKey(k) && !_s.containsKey(ko)) return (wk == null ? null : _cf[wk]) ?? _cf[k] ?? tr(ko);
    return tr(ko);
  }

  /// 한국어 문장을 고른 화면 언어로. 표에 없으면 그대로.
  static String tr(String ko) {
    if (code == 'ko' || ko.isEmpty || !_hangul.hasMatch(ko)) return ko;
    final hit = _s[ko];
    if (hit != null) return hit;
    final m = _memo[ko];
    if (m != null) return m;
    var out = ko;
    final trimmed = ko.trim();
    final h2 = trimmed.length != ko.length ? _s[trimmed] : null;
    if (h2 != null) {
      out = ko.replaceFirst(trimmed, h2);
    } else {
      for (final (re, tpl) in _t) {
        final mm = re.firstMatch(ko);
        if (mm == null) continue;
        out = tpl.replaceAllMapped(RegExp('\u0001(\\d+)\u0002'), (x) => tr(mm.group(int.parse(x[1]!) + 1) ?? ''));
        break;
      }
      // 「💡 …」「☕ 수업 끝나고」처럼 앞에 그림 글자·기호가 붙은 글 — 앞을 떼고 뒤만 옮긴다
      if (identical(out, ko)) {
        final pm = _lead.firstMatch(trimmed);
        if (pm != null) {
          final rest = tr(pm[2]!);
          if (rest != pm[2]) out = ko.replaceFirst(trimmed, '${pm[1]}$rest');
        }
      }
    }
    if (_memo.length > 4000) _memo.clear();
    return _memo[ko] = out;
  }
}
