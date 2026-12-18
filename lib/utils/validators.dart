/// Проверки полей формы оформления заказа. Возвращают текст ошибки или null.
abstract final class Validators {
  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Введите имя';
    if (text.length < 2) return 'Слишком короткое имя';
    return null;
  }

  /// Казахстанский номер: +7 7XX XXX XX XX или 8 7XX XXX XX XX.
  static String? phone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Введите телефон';
    final ok =
        digits.length == 11 &&
        (digits.startsWith('7') || digits.startsWith('8'));
    return ok ? null : 'Формат: +7 707 123 45 67';
  }

  static String? address(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < 5) return 'Укажите адрес доставки';
    return null;
  }
}
