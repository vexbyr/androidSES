import 'package:flutter_test/flutter_test.dart';
import 'package:narxoz_store/screens/profile/profile_screen.dart';

void main() {
  test('инициалы из email', () {
    expect(initials('aigerim.k@narxoz.kz'), 'AK');
    expect(initials('demo@narxoz.kz'), 'D');
    expect(initials('@x'), '?');
  });
}
