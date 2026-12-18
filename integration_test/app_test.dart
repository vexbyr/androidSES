import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:narxoz_store/main.dart' as app;
import 'package:narxoz_store/router/app_router.dart';
import 'package:narxoz_store/widgets/product_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Ждём появления виджета: данные приходят из сети, фиксированный pump не подходит.
Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 60; i++) {
    await tester.pump(const Duration(milliseconds: 250));
    if (finder.evaluate().isNotEmpty) return;
  }
  fail('Не дождались виджета: $finder');
}

Future<void> startApp(WidgetTester tester) async {
  // Чистое состояние: без корзины, избранного и сохранённой темы.
  final prefs = await SharedPreferences.getInstance();
  await prefs.clear();
  appRouter.go('/');
  await app.main();
  await tester.pump();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('каталог загружается и показывает карточки', (tester) async {
    await startApp(tester);
    await pumpUntilFound(tester, find.byType(ProductCard));
    expect(find.byType(ProductCard), findsWidgets);
    // Товар может быть и в «Хитах», и в общей сетке.
    expect(find.text('Худи Narxoz Classic'), findsWidgets);
  });

  testWidgets('товар → размер → в корзину → бейдж = 1', (tester) async {
    await startApp(tester);
    await pumpUntilFound(tester, find.byType(ProductCard));

    // .last — карточка в общей сетке (первая может быть в «Хитах» за краем экрана).
    // pumpAndSettle не подходит: промо-карусель и skeleton анимируются бесконечно.
    final card = find.text('Худи Narxoz Classic').last;
    await tester.ensureVisible(card);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(card);
    await pumpUntilFound(tester, find.text('Размер'));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.ensureVisible(find.text('M'));
    await tester.tap(find.text('M'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('В корзину'));
    await tester.pump(const Duration(milliseconds: 500));

    // Бейдж: число 1 рядом с иконкой корзины в AppBar.
    expect(
      find.descendant(of: find.byType(Badge), matching: find.text('1')),
      findsWidgets,
    );
  });

  testWidgets('переключение темы в профиле', (tester) async {
    await startApp(tester);
    await pumpUntilFound(tester, find.byType(ProductCard));

    await tester.tap(find.text('Профиль'));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Тёмная тема'))).brightness,
      Brightness.light,
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(
      Theme.of(tester.element(find.text('Тёмная тема'))).brightness,
      Brightness.dark,
    );
  });
}
