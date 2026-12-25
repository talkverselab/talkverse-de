import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:flutter/material.dart' as m;
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/l10n.dart';
import 'package:german_universe/core/ui_lang.dart';
import 'package:german_universe/services/dialogue_service.dart';
import 'package:german_universe/services/word_service.dart';
import 'package:german_universe/widgets/lemma_chips.dart';
import 'package:german_universe/widgets/word_sheet.dart';

/// 낱말을 눌렀을 때 엉뚱한 뜻이 나오지 않는지(12-26 uk 공통 점검).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => UiLang.debugSet('ko'));

  test('대소문자가 다른 두 낱말은 글자 그대로 찾는다', () async {
    await WordService.instance.ensureLoaded();
    final s = WordService.instance;
    for (final w in ['Laden', 'laden', 'Essen', 'essen', 'Weg', 'weg', 'Morgen', 'morgen', 'Arm', 'arm']) {
      expect(s.lookup(w)?.word, w);
    }
    expect(s.lookup('laden')!.ko, isNot(s.lookup('Laden')!.ko));
    expect(s.lookup('HAUS')?.word, 'Haus');
    expect((await s.byLemmas(['laden']))['laden']!.word, 'laden');
  });

  test('영어에만 있는 낱말 열쇠가 고른 언어 번역을 이기지 않는다', () {
    UiLang.debugSet('nl', bundle: '{"s":{}}', content: '{"s":{"~때문에":"omdat"},"c":{}}', fallback: json.encode({'s': {'밤': 'night'}, 'c': {'weil\t~때문에': 'because', 'Nacht\t밤': 'night!'}}));
    expect(UiLang.trWord('~때문에', 'weil'), 'omdat');
    expect(UiLang.trWord('밤', 'Nacht'), 'night');
  });

  test('모든 화면 언어 · 모든 낱말 — 칩의 짧은 뜻은 그 낱말 번역의 첫 뜻이고 한국어가 남지 않는다', () async {
    await WordService.instance.ensureLoaded();
    final rows = const CsvToListConverter(eol: '\n', shouldParseNumbers: false).convert(File('assets/data/freq/lang_de_top.csv').readAsStringSync());
    final words = [for (final r in rows.skip(1)) if (r.length > 8 && '${r[8]}'.trim().isEmpty) WordEntry(word: '${r[1]}', reading: '', ko: '${r[3]}')];
    expect(words.length, greaterThan(2000));
    final han = RegExp('[가-힣]');
    Map<String, String> tr(String c) => {
          for (final f in (Directory('data/i18n/content_tr/$c').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList()..sort((a, b) => a.path.compareTo(b.path))))
            if (!f.path.endsWith('line_extra.json')) for (final e in (json.decode(f.readAsStringSync()) as Map).entries) '${e.key}': '${e.value}'
        };
    for (final (c, _, _) in UiLang.langs) {
      if (c == 'ko') continue;
      final t = tr(c);
      final ui = File('assets/data/i18n/$c.json').readAsStringSync();
      final uiS = (json.decode(ui) as Map)['s'] as Map;
      UiLang.debugSet(c, bundle: ui, content: json.encode({'s': {for (final e in t.entries) if (!e.key.contains('\t')) e.key: e.value}, 'c': {for (final e in t.entries) if (e.key.contains('\t') || uiS.containsKey(e.key)) e.key: e.value}}));
      for (final w in words) {
        final want = t['${w.word}\t${w.ko.trim()}'] ?? t[w.ko.trim()] ?? uiS[w.ko.trim()];
        final got = UiLang.trWord(w.ko, w.word), chip = chipGloss(w);
        expect(got, want, reason: '$c ${w.word}');
        expect(han.hasMatch(got), isFalse, reason: '$c ${w.word} $got');
        expect(chip.isNotEmpty && got.startsWith(chip), isTrue, reason: '$c ${w.word} [$got] → [$chip]');
      }
    }
  });

  testWidgets('칩과 낱말 창 — 화면 문구가 아니라 낱말 뜻', (t) async {
    await t.runAsync(() => WordService.instance.ensureLoaded());
    final e = WordService.instance.lookup('Recht')!;
    UiLang.debugSet('en', bundle: json.encode({'s': {e.ko: 'Terms', e.ko.split('/').first: 'Permission'}}), content: json.encode({'c': {'Recht\t${e.ko}': 'right / law'}}));
    const turn = DialogueTurn(num: 1, speaker: 'A', tl: 'Du hast Recht.', rd: '', ko: '', gloss: '', note: '', tags: [], lemmas: [Lemma('Recht', 'Recht', '')]);
    await t.pumpWidget(const m.MaterialApp(home: m.Scaffold(body: LemmaChips(turn: turn))));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    expect(find.text('right'), findsOneWidget);
    await t.tap(find.text('Recht'));
    await t.pumpAndSettle();
    expect(find.byType(WordSheet), findsOneWidget);
    expect(find.text('right / law'), findsOneWidget);
    expect(find.text('Terms'), findsNothing);
  });

  test('회화 칩 — 문장에 있는 글자만, 기본형 표기는 단어장과 대소문자까지 같다', () async {
    await WordService.instance.ensureLoaded();
    final bad = <String>[];
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      final d = json.decode(f.readAsStringSync()) as Map;
      final units = d['turns'] is List ? [d] : [...(d['episodes'] as List? ?? const [])];
      for (final u in units) {
        for (final x in (u as Map)['turns'] as List? ?? const []) {
          final s = '${(x as Map)['es'] ?? x['tl'] ?? ''}';
          for (final l in x['lemmas'] as List? ?? const []) {
            if (!s.contains('${l[0]}')) bad.add('${f.path} ${x['num']} ${l[0]} 없음');
            final e = WordService.instance.lookup('${l[1]}');
            if (e != null && e.word != '${l[1]}') bad.add('${f.path} ${x['num']} ${l[1]} ≠ ${e.word}');
          }
        }
      }
    }
    expect(bad, isEmpty);
  });
}
