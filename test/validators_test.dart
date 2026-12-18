import 'package:flutter_test/flutter_test.dart';
import 'package:narxoz_store/utils/validators.dart';

void main() {
  group('имя', () {
    test('пустое и из одной буквы — ошибка', () {
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('   '), isNotNull);
      expect(Validators.name('А'), isNotNull);
    });
    test('нормальное имя проходит', () {
      expect(Validators.name('Айгерим'), isNull);
    });
  });

  group('телефон', () {
    test('казахстанские форматы проходят', () {
      expect(Validators.phone('+7 707 123 45 67'), isNull);
      expect(Validators.phone('87071234567'), isNull);
      expect(Validators.phone('+7 (707) 123-45-67'), isNull);
    });
    test('короткий, пустой или чужой код — ошибка', () {
      expect(Validators.phone(''), isNotNull);
      expect(Validators.phone('12345'), isNotNull);
      expect(Validators.phone('+1 707 123 45 67'), isNotNull);
      expect(Validators.phone('80000000000'), isNotNull);
    });
  });

  test('адрес доставки обязателен', () {
    expect(Validators.address(''), isNotNull);
    expect(Validators.address('Абая 10, кв 5'), isNull);
  });
}
