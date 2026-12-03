import 'ui_lang.dart';

export 'ui_lang.dart' show UiLang;

/// 화면 문구(메뉴·버튼·안내) — 고른 화면 언어([UiLang])의 번역 묶음에서 찾고, 없으면 한국어 그대로.
/// 옛 사전(l10n_dict.dart 의 영어·일본어·중국어)은 2026-12-03 번역 묶음 `i18n/<코드>.json` 으로 옮겼다.
String tr(String ko) => UiLang.tr(ko);

/// 보간 문구 — 템플릿의 `{0}`, `{1}`… 자리에 값을 채운다. 번역 묶음에는 템플릿째 들어 있다.
/// 예) trf('{0}단계 · 문장당 {1}초', [stage, sec])
String trf(String template, List<Object?> args) {
  var s = UiLang.tr(template);
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  return s;
}
