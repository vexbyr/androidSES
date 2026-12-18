import 'dart:async';

import 'package:flutter/foundation.dart';

/// Откладывает действие: если вызвать run ещё раз раньше, чем истечёт [delay],
/// предыдущий вызов отменяется. Так поиск не срабатывает на каждую букву.
class Debouncer {
  Debouncer({this.delay = const Duration(milliseconds: 400)});

  final Duration delay;
  Timer? _timer;

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(delay, action);
  }

  void dispose() => _timer?.cancel();
}
