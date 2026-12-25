import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart' as m;
import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/l10n.dart';
import 'package:german_universe/core/tr_text.dart' as trt;
import 'package:german_universe/screens/sense_course_screen.dart' show markedSpans;
import 'package:german_universe/screens/ui_lang_select_screen.dart';
import 'package:german_universe/services/ko_reading.dart';
import 'package:german_universe/services/learner_prefs.dart';
import 'package:german_universe/services/script_sync.dart';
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
    expect(UiLang.code, UiLang.guess()); // 고르기 전에는 기기 언어로 짐작(12-25)
    expect(UiLang.chosen, isFalse);
    // 새 키가 있으면 그것이 먼저
    SharedPreferences.setMockInitialValues({'de_migrated_v1': true, 'de_app_lang': 'en', 'de_ui_lang': 'th'});
    await UiLang.init();
    expect(UiLang.code, 'th'); // 새 키가 옛 키보다 먼저 — 태국어 묶음으로 나온다
    expect(UiLang.tr('저장'), isNot('저장'));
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
    await t.runAsync(UiLang.init); // 짐작한 언어의 묶음을 실제 파일에서 읽는다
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

  group('학습 자료 뜻풀이 묶음', () {
    const ui = '{"s":{"저장":"Save","안녕!":"UI wins"}}';
    final content = json.encode({
      's': {'안녕!': 'Hi!', '한 판 더? 어서!': 'One more round? Come on!', '{name}, 어디야?': '{name}, where are you?', '봐, {이|1} 가방 진짜 이쁘다.': 'Look, {this|1} bag is really pretty.', '이': 'this'},
      't': [],
    });

    test('화면 문구 묶음 위에 얹는다 — 화면 문구가 이기고, 묶음에 없는 뜻풀이는 한국어 그대로', () {
      UiLang.debugSet('en', bundle: ui, content: content);
      expect(tr('저장'), 'Save');
      expect(tr('안녕!'), 'UI wins');
      expect(tr('한 판 더? 어서!'), 'One more round? Come on!');
      expect(tr('번역 없는 뜻풀이'), '번역 없는 뜻풀이');
      // 뜻풀이 묶음이 깨져 있어도 화면 문구는 나온다
      UiLang.debugSet('en', bundle: ui, content: '{깨짐');
      expect(tr('저장'), 'Save');
      expect(tr('한 판 더? 어서!'), '한 판 더? 어서!');
      // 한국어 화면이면 그대로
      UiLang.debugSet('ko');
      expect(tr('한 판 더? 어서!'), '한 판 더? 어서!');
    });

    test('{name} 이 든 뜻풀이 — 번역을 찾은 뒤에 이름을 넣는다. 독일어 원문 칸은 건드리지 않는다', () {
      LearnerPrefs.name.value = '';
      LearnerPrefs.gender.value = 'female';
      addTearDown(() => LearnerPrefs.gender.value = 'male');
      expect(LearnerPrefs.fill('{name}, 어디야?', ko: true), 'Stella, 어디야?');
      UiLang.debugSet('en', content: content);
      expect(LearnerPrefs.fill('{name}, 어디야?', ko: true), 'Stella, where are you?');
      expect(LearnerPrefs.fill('{name}, 없는 문장', ko: true), 'Stella, 없는 문장');
      expect(LearnerPrefs.fill('{name}, wo bist du?'), 'Stella, wo bist du?');
    });

    test('언어감각 색칠 표시 {조각|번호} — 번역에서도 같은 번호 조각이 색칠된다', () {
      UiLang.debugSet('en', content: content);
      const base = m.TextStyle(fontSize: 14);
      final spans = markedSpans(tr('봐, {이|1} 가방 진짜 이쁘다.'), base).cast<m.TextSpan>();
      expect(spans.map((x) => x.text).join(), 'Look, this bag is really pretty.');
      expect(spans.where((x) => x.style?.color != null).map((x) => x.text), ['this']);
    });

    testWidgets('뜻풀이는 Text 에서 번역되고, 한글 독음은 한국어가 아닌 화면에서 보이지 않는다(단추도)', (t) async {
      UiLang.debugSet('en', content: content);
      KoReadingPrefs.show.value = true;
      addTearDown(() => KoReadingPrefs.show.value = false);
      m.Widget app() => m.MaterialApp(
          key: m.UniqueKey(),
          home: m.Scaffold(
              appBar: m.AppBar(actions: const [KoReadingToggleAction()]),
              body: const m.Column(children: [trt.Text('이'), KoReadingText('이'), KoReadingText('구텐 탁'), trt.Text('한 판 더? 어서!')])));
      await t.pumpWidget(app());
      expect(find.text('this'), findsOneWidget);
      expect(find.text('이'), findsNothing); // 독음은 번역도 되지 않고(글자가 같은 낱말 뜻 「이」→this 와 섞이지 않는다) 보이지도 않는다
      expect(find.text('구텐 탁'), findsNothing);
      expect(find.byType(m.IconButton), findsNothing);
      expect(find.text('One more round? Come on!'), findsOneWidget);
      // 한국어 화면은 그대로 — 독음도 단추도 나온다
      UiLang.debugSet('ko');
      await t.pumpWidget(app());
      expect(find.text('이'), findsNWidgets(2));
      expect(find.text('구텐 탁'), findsOneWidget);
      expect(find.byType(m.IconButton), findsOneWidget);
      // 한국어 화면에서 독음을 꺼 두면 안 보인다(전과 같음)
      KoReadingPrefs.show.value = false;
      await t.pump();
      expect(find.text('구텐 탁'), findsNothing);
    });

    test('고른 언어 뜻풀이에 없는 문장은 영어 뜻풀이로 — 화면 문구 > 고른 언어 뜻풀이 > 영어 뜻풀이 > 한국어', () {
      const jaUi = '{"s":{"저장":"保存","안녕!":"UI"}}';
      const jaContent = '{"s":{"한 판 더? 어서!":"もう一回？ほら！"},"t":[["{0}편 남음","残り{0}話"]]}';
      final en = json.encode({
        's': {'안녕!': 'Hi!', '한 판 더? 어서!': 'One more round? Come on!', '영어만 있는 뜻': 'English only', '저장': 'Save'},
        't': [['{0}편 남음', '{0} left'], ['{0}쪽 남음', '{0} pages left']],
      });
      UiLang.debugSet('ja', bundle: jaUi, content: jaContent, fallback: en);
      expect(tr('저장'), '保存');
      expect(tr('안녕!'), 'UI');
      expect(tr('한 판 더? 어서!'), 'もう一回？ほら！');
      expect(tr('영어만 있는 뜻'), 'English only');
      expect(tr('3편 남음'), '残り3話'); // 틀도 고른 언어 것이 먼저
      expect(tr('3쪽 남음'), '3 pages left');
      expect(tr('어디에도 없는 뜻'), '어디에도 없는 뜻');
      // 고른 언어 뜻풀이 묶음이 아예 없거나 깨졌어도 영어 뜻풀이는 나온다
      UiLang.debugSet('ja', bundle: jaUi, fallback: en);
      expect(tr('한 판 더? 어서!'), 'One more round? Come on!');
      UiLang.debugSet('ja', bundle: jaUi, content: '{깨짐', fallback: en);
      expect(tr('영어만 있는 뜻'), 'English only');
      expect(tr('저장'), '保存');
      // 영어 묶음이 깨졌으면 버린다
      UiLang.debugSet('ja', bundle: jaUi, content: jaContent, fallback: '{깨짐');
      expect(tr('한 판 더? 어서!'), 'もう一回？ほら！');
      expect(tr('영어만 있는 뜻'), '영어만 있는 뜻');
    });

    test('켤 때 기기의 영어 묶음도 읽고, 서버에서는 고른 언어와 영어만 받는다', () async {
      final dir = Directory.systemTemp.createTempSync('ui_lang_fallback');
      final keep = ScriptSync.instance;
      addTearDown(() {
        ScriptSync.instance = keep;
        dir.deleteSync(recursive: true);
      });
      const enText = '{"s":{"한 판 더? 어서!":"One more round? Come on!","영어만 있는 뜻":"English only"}}';
      const jaText = '{"s":{"한 판 더? 어서!":"もう一回？ほら！"}}';
      String sha(String x) => sha1.convert(utf8.encode(x)).toString().substring(0, 12);
      final asked = <String>[];
      var online = false;
      ScriptSync.instance = ScriptSync.forTest(
          dir: dir,
          baseline: {'rev': 1, 'files': {}},
          fetch: (url) async {
            if (!online) return null;
            asked.add(url.split('/i18n_content/').last.split('?').first);
            if (url.endsWith('/i18n_content/index.json')) return json.encode({'en': sha(enText), 'ja': sha(jaText), 'th': 'x'});
            if (url.contains('/i18n_content/en.json')) return enText;
            if (url.contains('/i18n_content/ja.json')) return jaText;
            return null;
          });
      // 기기에 영어 묶음만 있다 → 일본어 화면에서 영어 뜻풀이가 나온다
      Directory('${dir.path}/i18n_content').createSync();
      File('${dir.path}/i18n_content/en.json').writeAsStringSync(enText);
      SharedPreferences.setMockInitialValues({'de_migrated_v1': true, 'de_ui_lang': 'ja'});
      await UiLang.init();
      expect(tr('한 판 더? 어서!'), 'One more round? Come on!');
      // 서버가 닿으면 고른 언어 것과 영어 것만 받아 바로 얹는다
      File('${dir.path}/i18n_content/en.json').deleteSync();
      online = true;
      await UiLang.set('ja');
      for (var i = 0; i < 50 && tr('영어만 있는 뜻') != 'English only'; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      expect(tr('한 판 더? 어서!'), 'もう一回？ほら！');
      expect(tr('영어만 있는 뜻'), 'English only');
      expect(asked.toSet(), {'index.json', 'ja.json', 'en.json'});
      // 한국어 화면은 아무것도 받지 않는다
      asked.clear();
      await UiLang.set('ko');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(asked, isEmpty);
      expect(tr('한 판 더? 어서!'), '한 판 더? 어서!');
    });

    test('앱을 연 뒤에 서버 원고가 늦게 와도 번역을 다시 읽고 화면에 알린다', () async {
      final dir = Directory.systemTemp.createTempSync('ui_lang_late');
      final keep = ScriptSync.instance;
      addTearDown(() {
        ScriptSync.instance = keep;
        dir.deleteSync(recursive: true);
      });
      const late = '{"s":{"저장":"保存（新）"}}';
      final sha = sha1.convert(utf8.encode(late)).toString().substring(0, 12);
      ScriptSync.instance = ScriptSync.forTest(
          dir: dir,
          baseline: {'rev': 1, 'files': {'i18n/ja.json': 'old'}},
          fetch: (url) async => url.contains('i18n_content')
              ? null
              : url.endsWith('/index.json')
                  ? json.encode({'rev': 2, 'files': {'i18n/ja.json': sha}})
                  : late);
      SharedPreferences.setMockInitialValues({'de_migrated_v1': true, 'de_ui_lang': 'ja'});
      await UiLang.init();
      expect(tr('저장'), isNot('保存（新）'));
      final before = UiLang.contentRev.value;
      expect(await ScriptSync.instance.refresh(), isTrue);
      await UiLang.reload();
      expect(tr('저장'), '保存（新）');
      expect(UiLang.contentRev.value, before + 1);
    });

    test('기기에 받아 둔 묶음을 켤 때 읽는다 — 고른 언어 것만', () async {
      final dir = Directory.systemTemp.createTempSync('ui_lang_content');
      final keep = ScriptSync.instance;
      addTearDown(() {
        ScriptSync.instance = keep;
        dir.deleteSync(recursive: true);
      });
      Directory('${dir.path}/i18n_content').createSync();
      File('${dir.path}/i18n_content/ja.json').writeAsStringSync('{"s":{"한 판 더? 어서!":"もう一回？ほら！"}}');
      ScriptSync.instance = ScriptSync.forTest(dir: dir, fetch: (_) async => null, baseline: {'rev': 1, 'files': {}});
      SharedPreferences.setMockInitialValues({'de_migrated_v1': true, 'de_ui_lang': 'ja'});
      await UiLang.init();
      expect(tr('한 판 더? 어서!'), 'もう一回？ほら！');
      expect(tr('저장'), isNot('저장')); // 앱에 실린 화면 문구 묶음도 같이
      SharedPreferences.setMockInitialValues({'de_migrated_v1': true, 'de_ui_lang': 'en'});
      await UiLang.init();
      expect(tr('한 판 더? 어서!'), '한 판 더? 어서!'); // 영어 묶음은 받은 적 없음
    });

    test('번역 원본·도구가 있다 — 원본 키가 겹치지 않고, 한글 독음과 같은 글자의 키가 없다', () {
      final seen = <String>{};
      for (final f in Directory('data/i18n/content_src').listSync().whereType<File>()) {
        for (final r in json.decode(f.readAsStringSync()) as List) {
          expect(seen.add(r['ko'] as String), isTrue, reason: '${f.path} ${r['ko']}');
        }
      }
      expect(seen.length, greaterThan(3000));
      final skipped = (json.decode(File('data/i18n/content_skipped.json').readAsStringSync()) as List).cast<String>();
      expect(seen.intersection(skipped.toSet()), isEmpty);
      // 회화 한 편의 뜻·메모·제목·장면이 모두 원본에 있다(독음과 같아 뺀 것 제외)
      final d = json.decode(File('assets/data/dialogues/R1/friends/r1_friends_a4.json').readAsStringSync()) as Map<String, dynamic>;
      for (final s in [d['title'], d['scene'], for (final x in d['turns'] as List) ...[x['ko'], x['note']]]) {
        if (s is String && RegExp('[가-힣]').hasMatch(s) && !skipped.contains(s)) expect(seen.contains(s), isTrue, reason: s);
      }
    });
  });

  test('낱말 뜻 번역 — 한국어 뜻이 같은 낱말을 가르고, 관사가 붙은 말도 찾는다', () {
    addTearDown(() => UiLang.debugSet('ko'));
    UiLang.debugSet('en', content: '{"s": {"차": "car"}, "t": [], "c": {"Tee\\t차": "tea"}}');
    expect(UiLang.trWord('차', 'Wagen'), 'car');
    expect(UiLang.trWord('차', 'Tee'), 'tea');
    expect(UiLang.trWord('차', 'der Tee'), 'tea');
  });
}
