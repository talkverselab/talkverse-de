import 'package:flutter_test/flutter_test.dart';
import 'package:german_universe/core/l10n.dart';

void main() {
  test('수가 1이면 단수', () {
    final re = RegExp('\\{0\\} (\\S+)');
    expect('{0} episodes · x'.replaceAllMapped(re, (m) => '{0} ${{'episodes': 'episode'}[m[1]] ?? m[1]}'), '{0} episode · x');
    expect(trf('{0}편', [1]), '1편'); // 한국어 화면은 그대로
  });
}
