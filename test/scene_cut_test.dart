import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/services/art_service.dart';

/// 회화 그림 — 대사를 컷 수로 고르게 나눈다(그림이 대사보다 앞서가지 않게, uk 12-26).
void main() {
  List<int?> all(int lines, List<int> cuts) => [for (var i = 1; i <= lines; i++) ArtService.cutNo(cuts, i, lines)];
  const four = [1, 2, 3, 4];

  test('줄 수별 컷', () {
    expect(all(6, four), [1, 1, 2, 3, 3, 4]);
    expect(all(8, four), [1, 1, 2, 2, 3, 3, 4, 4]);
    expect(all(10, four), [1, 1, 1, 2, 2, 3, 3, 3, 4, 4]);
    expect(all(12, four), [1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4]);
    expect(all(14, four), [1, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4]);
  });

  test('컷이 한 장·빠진 컷·없음', () {
    expect(all(12, [1]).toSet(), {1});
    expect(all(8, [4, 1, 2]), [1, 1, 2, 2, 2, 2, 4, 4]); // 3번이 없으면 가까운 앞 컷, 받은 순서와 상관없음
    expect(ArtService.cutNo(const [], 1, 8), isNull);
  });
}
