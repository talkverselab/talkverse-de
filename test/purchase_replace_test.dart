import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart';
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:german_universe/data/purchase.dart';

/// 안드로이드에서 구독 기간을 바꿀 때 옛 구독을 넘기는가(이중 구독 방지, 2026-12-25).
GooglePlayPurchaseDetails _p(String id, {int time = 0, PurchaseStateWrapper state = PurchaseStateWrapper.purchased}) =>
    GooglePlayPurchaseDetails.fromPurchase(PurchaseWrapper(
      orderId: 'o_$id', packageName: 'p', purchaseTime: time, purchaseToken: 't_$id', signature: 's', products: [id],
      isAutoRenewing: true, originalJson: '{}', isAcknowledged: true, purchaseState: state)).first;

void main() {
  setUp(() => Purchase.lang = 'de');

  test('월 → 연: 옛 월 구독을 넘긴다 — 처음 산 지 오래된(자동 갱신된) 구독도', () {
    final old = _p('lang_de_1m', time: DateTime(2025, 1, 1).millisecondsSinceEpoch);
    expect(Purchase.subToReplace('lang_de_1y', [old])?.productID, 'lang_de_1m');
  });

  test('넘기지 않는 것 — 같은 상품·다른 언어·종합·평생·결제 대기', () {
    expect(Purchase.subToReplace('lang_de_1y', const []), isNull);
    expect(Purchase.subToReplace('lang_de_1y', [_p('lang_de_1y')]), isNull);
    expect(Purchase.subToReplace('lang_de_1y', [_p('lang_tr_1m'), _p('all_1y'), _p('lang_de_life')]), isNull);
    expect(Purchase.subToReplace('lang_de_1y', [_p('lang_de_1m', state: PurchaseStateWrapper.pending)]), isNull);
    expect(Purchase.subToReplace('lang_de_life', [_p('lang_de_1m')]), isNull);
    expect(Purchase.subToReplace('all_1y', [_p('lang_de_1m')]), isNull);
  });

  test('둘이면 가장 최근 것', () {
    expect(Purchase.subToReplace('lang_de_1y', [_p('lang_de_1m', time: 1), _p('lang_de_3m', time: 2)])?.productID, 'lang_de_3m');
  });
}
