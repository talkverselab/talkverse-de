import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart' as m;
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/l10n.dart';
import 'package:german_universe/core/tr_text.dart' as trt;
import 'package:german_universe/screens/ui_lang_select_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => UiLang.debugSet('ko'));

  test('한국어일 때는 그대로', () {
    expect(UiLang.tr('저장'), '저장');
    expect(trf('{0}편 남음', [3]), '3편 남음');
  });

  test('한글이 없으면 그대로', () {
    UiLang.debugSet('en', bundle: '{"s":{"저장":"Save"}}');
    expect(UiLang.tr('Guten Tag'), 'Guten Tag');
  });

  test('묶음에 있으면 번역, 없으면 한국어 — tr·trf·값이 채워져 온 문장(틀)', () {
    UiLang.debugSet('en', bundle: json.encode({
      's': {'저장': 'Save', '{0}편 중 {1}편': '{1} of {0} episodes', '빈 값': ''},
      't': [['{0}개 남음', '{0} left']],
    }));
    expect(tr('저장'), 'Save');
    expect(tr(' 저장 '), ' Save ');
    expect(tr('없는 문구'), '없는 문구');
    expect(tr('빈 값'), '빈 값');
    expect(trf('{0}편 중 {1}편', [10, 2]), '2 of 10 episodes');
    expect(trf('{0}번째 없는 틀', [1]), '1번째 없는 틀');
    expect(UiLang.tr('7개 남음'), '7 left');
  });

  test('목록 = 한국어 + 번역 20개, 가르치는 말(독일어)은 없고 베트남어가 있다', () {
    final codes = [for (final l in UiLang.langs) l.$1];
    expect(codes.length, 21);
    expect(codes.toSet().length, 21);
    expect(codes.first, 'ko');
    expect(codes.contains('de'), isFalse);
    expect(codes, containsAll(['en', 'ja', 'zh-Hant', 'th', 'id', 'ms', 'fil', 'my', 'km', 'lo', 'hi', 'uz', 'kk', 'mn', 'es', 'pt', 'fr', 'it', 'nl', 'vi']));
  });

  test('옛 표시 언어를 이어받는다 — en·ja 그대로, 中文 → 繁體中文, 고른 적 없으면 처음에 묻는다. 옛 키는 그대로 둔다', () async {
    for (final (old, now) in const [('en', 'en'), ('ja', 'ja'), ('zh', 'zh-Hant'), ('ko', 'ko')]) {
      SharedPreferences.setMockInitialValues({'de_migrated_v1': true, 'de_app_lang': old});
      await UiLang.init();
      expect(UiLang.code, now, reason: old);
      expect(UiLang.chosen, isTrue);
      final p = await SharedPreferences.getInstance();
      expect(p.getString('de_ui_lang'), now);
      expect(p.getString('de_app_lang'), old);
    }
    SharedPreferences.setMockInitialValues({'de_migrated_v1': true});
    await UiLang.init();
    expect(UiLang.code, 'ko');
    expect(UiLang.chosen, isFalse);
    // 새 키가 있으면 그것이 먼저
    SharedPreferences.setMockInitialValues({'de_migrated_v1': true, 'de_app_lang': 'en', 'de_ui_lang': 'th'});
    await UiLang.init();
    expect(UiLang.code, 'th'); // 태국어 묶음이 아직 없어도 고른 값은 남고 화면은 한국어로 나온다
    expect(UiLang.tr('저장'), '저장');
  });

  test('앱에 실린 번역 묶음 — 자리표가 원문과 같고 한글이 남지 않음, 독일어 묶음은 없음', () {
    final ph = RegExp(r'\{\d+\}');
    List<String> phs(String s) => [for (final x in ph.allMatches(s)) x[0]!]..sort();
    expect(File('assets/data/i18n/de.json').existsSync(), isFalse);
    final ok = {for (final l in UiLang.langs) l.$1};
    for (final f in Directory('assets/data/i18n').listSync().whereType<File>()) {
      final code = f.uri.pathSegments.last.replaceAll('.json', '');
      expect(ok.contains(code), isTrue, reason: f.path);
      final j = json.decode(f.readAsStringSync()) as Map<String, dynamic>;
      (j['s'] as Map<String, dynamic>).forEach((k, v) {
        expect(phs('$v'), phs(k), reason: '$code $k');
        expect(RegExp('[가-힣]').hasMatch('$v'), isFalse, reason: '$code $k');
      });
      expect(j['t'], isA<List>());
    }
  });

  testWidgets('Text 가 화면 언어를 따라간다 — 한국어 문장만 옮기고 독일어는 그대로', (t) async {
    UiLang.debugSet('en', bundle: '{"s":{"저장":"Save"}}');
    await t.pumpWidget(const m.MaterialApp(home: m.Column(children: [trt.Text('저장'), trt.Text('Guten Tag'), trt.Text('번역 없는 말')])));
    expect(find.text('Save'), findsOneWidget);
    expect(find.text('Guten Tag'), findsOneWidget);
    expect(find.text('번역 없는 말'), findsOneWidget);
  });

  testWidgets('화면 언어 고르기 — 고르면 저장하고 onDone', (t) async {
    SharedPreferences.setMockInitialValues({'de_migrated_v1': true});
    await UiLang.init();
    var done = false;
    await t.pumpWidget(m.MaterialApp(home: UiLangSelectScreen(onDone: () => done = true)));
    expect(find.text('Deutsch'), findsNothing);
    expect(find.text('Tiếng Việt'), findsOneWidget);
    await t.tap(find.text('日本語'));
    await t.pump();
    await t.runAsync(() async {
      await t.tap(find.byType(m.FilledButton));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.pump();
    expect(done, isTrue);
    expect(UiLang.code, 'ja');
    expect(UiLang.chosen, isTrue);
    expect((await SharedPreferences.getInstance()).getString('de_ui_lang'), 'ja');
  });
}
