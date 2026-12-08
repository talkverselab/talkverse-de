import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/cliff.dart';

void main() {
  test('절벽 구간 내부 키 R1~R6 → 화면 L0·L0·L1·L2·L3·L4(L0A·L0B 는 쓰지 않음), 다른 키는 그대로', () {
    expect([for (final k in ['R1', 'R2', 'R3', 'R4', 'R5', 'R6', 'C', 'ALL', 'X']) cliffLabel(k)], ['L0', 'L0', 'L1', 'L2', 'L3', 'L4', 'C', 'ALL', 'X']);
    expect(kCliffNames.any((n) => n.contains('A') || n.contains('B')), isFalse);
  });
  test('확정 구간(2026-12-02) — L0 1~70 · L1 71~399 · L2 400~720 · L3 721~1,444 · L4 1,445~2,504', () {
    expect([for (final b in kCliffBands) '${b.name} ${b.from}-${b.to}'], ['L0 1-70', 'L1 71-399', 'L2 400-720', 'L3 721-1444', 'L4 1445-2504']);
    expect(kWordCliffs, [53, 70, 399, 720, 1444, 2504]);
    expect(kWordListEnd, kCliffBands.last.to);
    // 화면 단계의 내부 키가 끝 순위와 맞물린다
    for (final b in kCliffBands) {
      expect(kWordCliffs[int.parse(b.keys.last.substring(1)) - 1], b.to, reason: b.name);
      expect(b.keys.map(cliffLabel).toSet(), {b.name});
    }
  });
  test('회화 단계 번호는 L1~L4 만(R0·R5 는 번호 없음)', () {
    expect([for (var i = 0; i <= 5; i++) levelLabel('R$i')], ['', 'L1', 'L2', 'L3', 'L4', '']);
  });
  test('언어감각 L<n> → <n>단계', () => expect([senseLabel('L1'), senseLabel('L10')], ['1단계', '10단계']));
  test('언어감각 번호는 원고 차례 — 새 세션을 끼우거나 차례를 바꿔도 1부터 차례대로', () {
    const ids = ['L1', 'L2b', 'L3', 'L2'];
    expect([for (final id in ids) senseLabel(id, ids)], ['1단계', '2단계', '3단계', '4단계']);
    expect(senseLabel('L7', ids), '7단계'); // 목록에 없으면 id 의 숫자
  });
  test('화면 글에 내부 키(R1~R6)·옛 이름(L0A·L0B)이 남지 않음 — 한·일·중 글자 옆도', () {
    final old = RegExp(r'(?<![A-Za-z0-9])(R[1-6]|L0A|L0B)(?![0-9A-Za-z])');
    // 화면 문구 번역 묶음(옛 사전 kDictEn·kDictJa 를 옮긴 것 + 새 번역) 전부
    final files = Directory('assets/data/i18n').listSync().whereType<File>().where((f) => f.path.endsWith('.json')).toList();
    expect(files, isNotEmpty);
    for (final f in files) {
      final d = (json.decode(f.readAsStringSync()) as Map<String, dynamic>)['s'] as Map<String, dynamic>;
      for (final e in d.entries) {
        expect(old.hasMatch(e.key) || old.hasMatch('${e.value}'), isFalse, reason: '${f.path} ${e.value}');
      }
    }
  });
}
