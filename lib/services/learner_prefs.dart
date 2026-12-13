import 'package:flutter/foundation.dart';
import '../core/prefs.dart';
import '../core/ui_lang.dart';

/// 학습자 프로필(「나」) — 2026-11-02 사용자 지시 "성별이 정해지면 나가 나오는 거니까".
/// 회화의 화자 A = 학습자. 성별 → A 의 목소리(나중엔 장면 그림의 A 도), 이름 → `{name}` 자리.
class LearnerPrefs {
  LearnerPrefs._();
  static const _kName = 'learner_name';
  static const _kGender = 'learner_gender'; // male | female

  static final ValueNotifier<String> name = ValueNotifier('');
  static final ValueNotifier<String> gender = ValueNotifier('male');

  static Future<void> load() async {
    final p = await Prefs.getInstance();
    name.value = p.getString(_kName) ?? '';
    gender.value = p.getString(_kGender) ?? 'male';
    // 처음 연 날 — 프로필 「N일차」(늘 1로 나오던 것, 외부 리뷰 12-13)
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
    var first = p.getInt('learner_first_day');
    if (first == null) {
      first = today;
      await p.setInt('learner_first_day', first);
    }
    dayCount = ((today - first) / 86400000).round() + 1;
  }

  /// 처음 연 날부터 며칠째인가(첫날 = 1).
  static int dayCount = 1;

  static Future<void> setName(String v) async {
    name.value = v.trim();
    (await Prefs.getInstance()).setString(_kName, name.value);
  }

  static Future<void> setGender(String v) async {
    gender.value = v == 'female' ? 'female' : 'male';
    (await Prefs.getInstance()).setString(_kGender, gender.value);
  }

  static bool get isFemale => gender.value == 'female';

  /// 화자 코드 → 목소리 성별. A = 학습자(프로필), C = 남성 조연, 그 밖(B·D) = 여성.
  static String voiceGender(String speaker) => speaker == 'A' ? gender.value : (speaker == 'C' ? 'male' : 'female');

  /// 이름을 정하지 않았을 때 쓰는 기본 이름 — 전 언어 남 Alex · 여 Stella(2026-12-02 사용자 「글로벌앱이야」, uk 전달).
  static String get defaultName => isFemale ? 'Stella' : 'Alex';

  /// 본문의 `{name}` 치환. 이름이 없으면 성별에 맞는 기본 이름(Alex·Stella).
  /// [ko] = 한국어 뜻풀이 칸 — 화면 언어가 한국어가 아니면 이름을 넣기 전에 번역 묶음에서 찾는다(키에 `{name}` 이 그대로 들어 있다).
  static String fill(String text, {bool ko = false}) {
    if (ko) text = UiLang.tr(text);
    if (!text.contains('{')) return text;
    final n = name.value.isNotEmpty ? name.value : defaultName;
    return text.replaceAll('{name}', n).replaceAll(RegExp(r'\{(country|city|lang)\}'), '○○');
  }
}
