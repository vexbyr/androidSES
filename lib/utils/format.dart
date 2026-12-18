import 'package:flutter/widgets.dart';

/// 18990 -> "18 990 ₸"
String formatPrice(num value) {
  final digits = value.round().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final fromEnd = digits.length - i;
    buffer.write(digits[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1 && digits[i] != '-') {
      buffer.write('\u00A0');
    }
  }
  return '${buffer.toString()}\u00A0₸';
}

/// Пропорции карточки: при крупном системном шрифте карточка становится выше,
/// чтобы название и цена не обрезались.
double cardAspectRatio(BuildContext context) {
  final scale = MediaQuery.textScalerOf(context).scale(1);
  return 0.68 / (1 + (scale - 1) * 0.6);
}
