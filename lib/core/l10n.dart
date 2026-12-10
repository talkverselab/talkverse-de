import 'ui_lang.dart';

export 'ui_lang.dart' show UiLang;

/// 화면 문구(메뉴·버튼·안내) — 고른 화면 언어([UiLang])의 번역 묶음에서 찾고, 없으면 한국어 그대로.
/// 옛 사전(l10n_dict.dart 의 영어·일본어·중국어)은 2026-12-03 번역 묶음 `i18n/<코드>.json` 으로 옮겼다.
String tr(String ko) => UiLang.tr(ko);

/// 보간 문구 — 템플릿의 `{0}`, `{1}`… 자리에 값을 채운다. 번역 묶음에는 템플릿째 들어 있다.
/// 예) trf('{0}단계 · 문장당 {1}초', [stage, sec])
String trf(String template, List<Object?> args) {
  var s = UiLang.tr(template);
  // 수가 1이면 뒤에 오는 복수 낱말을 단수로(「1 episodes」→「1 episode」, uk 12-10 영어 화면 확인)
  final sing = _singular[UiLang.code];
  if (sing != null) {
    for (var i = 0; i < args.length; i++) {
      if (args[i] != 1) continue;
      s = s.replaceAllMapped(RegExp('\\{$i\\} (\\S+)'), (m) => '{$i} ${sing[m[1]] ?? m[1]}');
    }
  }
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  return s;
}

/// 화면 언어별 「복수 → 단수」(수 바로 뒤 낱말만). 셀 때 낱말 꼴이 바뀌지 않는 언어는 넣지 않는다.
const Map<String, Map<String, String>> _singular = {
  'en': {'episodes': 'episode', 'items': 'item', 'sentences': 'sentence', 'words': 'word', 'lessons': 'lesson', 'turns': 'turn', 'days': 'day', 'levels': 'level', 'stages': 'stage', 'cards': 'card', 'questions': 'question'},
  'es': {'episodios': 'episodio', 'elementos': 'elemento', 'frases': 'frase', 'palabras': 'palabra', 'lecciones': 'lección', 'días': 'día'},
  'pt': {'episódios': 'episódio', 'itens': 'item', 'frases': 'frase', 'palavras': 'palavra', 'lições': 'lição', 'dias': 'dia'},
  'fr': {'épisodes': 'épisode', 'entrées': 'entrée', 'phrases': 'phrase', 'mots': 'mot', 'leçons': 'leçon', 'jours': 'jour'},
  'it': {'episodi': 'episodio', 'voci': 'voce', 'frasi': 'frase', 'parole': 'parola', 'lezioni': 'lezione', 'giorni': 'giorno'},
  'nl': {'afleveringen': 'aflevering', 'zinnen': 'zin', 'woorden': 'woord', 'lessen': 'les', 'dagen': 'dag'},
};
