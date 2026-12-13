import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/services/usage.dart';

/// 열람 기록 화면 ID 규칙(USAGE_LOG.md) — tools/usage_catalog_de.py 가 내보내는 목록과 같은 모양이어야 센다.
void main() {
  test('결제 화면 한 줄·환불 기준 문구', () {
    expect(Usage.storeRefundLine, '환불은 구입한 스토어의 정책에 따릅니다.'); // 외부 리뷰 12-13 — 자체 환불 비율 문구를 내림
    expect(Usage.refundLine(30), Usage.storeRefundLine);
    expect(Usage.lang, 'de');
  });
}
