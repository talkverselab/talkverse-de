import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/ui_lang.dart';
import 'package:german_universe/services/chunk_index_service.dart';

/// 표현 찾기 — 화면 언어로 옮긴 뜻에서도 찾는다(12-26 uk 공통 점검 자).
void main() {
  tearDown(() => UiLang.debugSet('ko'));

  test('화면 언어의 뜻 · 독일어 · 한국어로 찾기', () {
    final s = ChunkIndexService.instance
      ..debugFill(const [
        IndexedSentence('Die Hand ist kalt.', '', '손이 차가워.', '', ''),
        IndexedSentence('Ich trinke Wasser.', '', '나는 물을 마셔.', '', ''),
      ]);
    expect(s.search('물을').single.sentences.single.tl, 'Ich trinke Wasser.');
    expect(s.search('water'), isEmpty);
    UiLang.debugSet('en', bundle: json.encode({'s': {'손이 차가워.': 'My hand is cold.', '나는 물을 마셔.': 'I drink Water.'}}));
    expect(s.search('water').single.sentences.single.tl, 'Ich trinke Wasser.');
    expect(s.search('hand').map((h) => h.chunk).take(2), ['Hand', 'hand']); // 독일어가 딱 맞으면 먼저, 그다음 뜻
    UiLang.debugSet('th', bundle: json.encode({'s': {'나는 물을 마셔.': 'ฉันดื่มน้ำ'}}));
    expect(s.search('น้ำ').first.sentences.single.tl, 'Ich trinke Wasser.');
  });
}
