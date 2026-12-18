import 'package:flutter_test/flutter_test.dart';
import 'package:narxoz_store/utils/format.dart';

void main() {
  test('formatPrice разделяет тысячи и добавляет ₸', () {
    expect(formatPrice(18990), '18\u00A0990\u00A0₸');
    expect(formatPrice(500), '500\u00A0₸');
    expect(formatPrice(1250000.0), '1\u00A0250\u00A0000\u00A0₸');
  });
}
