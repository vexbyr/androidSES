import 'package:flutter_test/flutter_test.dart';
import 'package:narxoz_store/utils/debouncer.dart';

void main() {
  // testWidgets даёт управляемые часы: pump(duration) «перематывает» время.
  testWidgets('срабатывает один раз после паузы', (tester) async {
    final debouncer = Debouncer();
    var calls = 0;
    debouncer.run(() => calls++);
    await tester.pump(const Duration(milliseconds: 200));
    debouncer.run(() => calls++);
    await tester.pump(const Duration(milliseconds: 200));
    expect(calls, 0); // с последнего вызова прошло только 200 мс
    await tester.pump(const Duration(milliseconds: 250));
    expect(calls, 1);
  });

  testWidgets('dispose отменяет отложенное действие', (tester) async {
    final debouncer = Debouncer();
    var calls = 0;
    debouncer.run(() => calls++);
    debouncer.dispose();
    await tester.pump(const Duration(seconds: 1));
    expect(calls, 0);
  });
}
