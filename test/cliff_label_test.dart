import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/cliff.dart';
import 'package:german_universe/core/l10n_dict.dart';

void main() {
  test('절벽 구간 R1~R5 → L0A·L0B·L1·L2·L3, 다른 키는 그대로', () {
    expect([for (final k in ['R1', 'R2', 'R3', 'R4', 'R5', 'C', 'ALL']) cliffLabel(k)], ['L0A', 'L0B', 'L1', 'L2', 'L3', 'C', 'ALL']);
  });
  test('회화 단계 번호는 L1~L4 만(R0·R5 는 번호 없음)', () {
    expect([for (var i = 0; i <= 5; i++) levelLabel('R$i')], ['', 'L1', 'L2', 'L3', 'L4', '']);
  });
  test('언어감각 L<n> → S<n>', () => expect([senseLabel('L1'), senseLabel('L10')], ['S1', 'S10']));
  test('언어감각 번호는 원고 차례 — 새 세션을 끼우거나 차례를 바꿔도 1부터 차례대로', () {
    const ids = ['L1', 'L2b', 'L3', 'L2'];
    expect([for (final id in ids) senseLabel(id, ids)], ['S1', 'S2', 'S3', 'S4']);
    expect(senseLabel('L7', ids), 'S7'); // 목록에 없으면 id 의 숫자
  });
  test('번역에 옛 구간 이름(R1~R5·L4)이 남지 않음 — 한·일·중 글자 옆도', () {
    final old = RegExp(r'(?<![A-Za-z0-9])(R[1-5]|L4)(?![0-9A-Za-z])');
    for (final d in [kDictEn, kDictJa, kDictZh]) {
      for (final e in d.entries) {
        expect(old.hasMatch(e.key) || old.hasMatch(e.value), isFalse, reason: e.value);
      }
    }
  });
}
