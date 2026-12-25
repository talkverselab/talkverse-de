import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/services/art_service.dart';
import 'package:german_universe/services/word_service.dart';

/// 낱말 그림 — 낱말이 정확히 맞을 때만(uk 12-26). 순위로 찾지 않고, 독일어는 대소문자도 가린다.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final art = ArtService.instance;
  setUpAll(() => art.setForTest(json.encode({
        'base': 'https://x/art/',
        'items': [
          for (final (i, w) in ['anzeigen', 'sie', 'morgen', 'Fest', 'Weg', 'essen', 'Essen', 'Kaffee', 'kommen', 'okay', 'Moin'].indexed)
            {'word': w, 'rank': i + 1, 'key_512': '$w.webp'},
        ],
      })));

  test('목록에 없는 낱말은 그림 없음, 대소문자가 다른 낱말도 남의 그림을 쓰지 않는다', () async {
    expect(await art.urlFor('Kaffee'), 'https://x/art/Kaffee.webp');
    for (final w in ['seitdem', 'der', 'weg', 'fest', 'Morgen']) {
      expect(await art.urlFor(w), isNull, reason: w);
    }
    expect(await art.urlFor('Okay'), 'https://x/art/okay.webp'); // 같은 말, 표기만 다름
    expect(await art.urlFor('moin'), 'https://x/art/Moin.webp');
  });

  test('대사 속 낱말 — 적힌 대소문자 그대로, 문장 첫말은 뜻이 갈리지 않을 때만 소문자로도', () async {
    Future<String?> pick(String s) async => (await art.urlInText(s))?.key;
    expect(await pick('Haben Sie es?'), isNull);
    expect(await pick('Guten Morgen!'), isNull);
    expect(await pick('Halt es fest.'), isNull);
    expect(await pick('Er ist weg.'), isNull);
    expect(await pick('Bis morgen!'), 'morgen');
    expect(await pick('Das Essen ist da.'), 'Essen');
    expect(await pick('Ich will essen.'), 'essen');
    expect(await pick('Gut. Kommen wir rein?'), 'kommen');
    expect(await pick('„Kaffee, bitte.“'), 'Kaffee');
    expect(await pick('Sie sind da.'), isNull);
    expect(await pick('Essen wir?'), isNull); // 음식인지 먹다인지 알 수 없다
  });

  test('단어표에 사람 이름이 학습 낱말로 없다', () async {
    await WordService.instance.ensureLoaded();
    final names = 'Tom John Jack Max Anna Peter Paul Hans Karl Ben Frank David Michael Harry Leo Lisa Sarah Maria Martin Thomas Georg James Robert Alex Nick Emma Laura Julia Brenner Müller Schmidt'.split(' ').toSet();
    expect({for (final e in WordService.instance.ranked) e.word}.intersection(names), isEmpty);
  });

  test('실제 회화 — 고른 그림의 낱말은 대사에 있다', () async {
    var n = 0;
    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'/R\d/').hasMatch(f.path))) {
      for (final t in (json.decode(f.readAsStringSync()) as Map)['turns'] as List) {
        final text = (t as Map)['es'] as String;
        final w = (await art.urlInText(text))?.key;
        if (w == null) continue;
        n++;
        expect(text.contains(w) || text.contains(w[0].toUpperCase() + w.substring(1)), isTrue, reason: '$w ← $text');
      }
    }
    expect(n, greaterThan(20));
  });
}
