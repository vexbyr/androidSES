import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:narxoz_store/models/product.dart';
import 'package:narxoz_store/providers/auth_provider.dart';
import 'package:narxoz_store/providers/cart_provider.dart';
import 'package:narxoz_store/providers/order_provider.dart';
import 'package:narxoz_store/screens/checkout/checkout_screen.dart';
import 'package:narxoz_store/services/auth_service.dart';
import 'package:narxoz_store/services/secure_storage_service.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('пустая форма не отправляется, заполненная создаёт заказ', (
    tester,
  ) async {
    final cart = CartProvider()
      ..add(
        Product.fromJson({
          'id': 'mug',
          'title': 'Кружка',
          'price': 4990,
          'stock': 5,
        }),
      );
    final orders = OrderProvider();
    final router = GoRouter(
      initialLocation: '/checkout',
      routes: [
        GoRoute(path: '/checkout', builder: (_, _) => const CheckoutScreen()),
        GoRoute(
          path: '/order/:id',
          builder: (_, state) => Text('done ${state.pathParameters['id']}'),
        ),
      ],
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: cart),
          ChangeNotifierProvider.value(value: orders),
          ChangeNotifierProvider(
            create: (_) =>
                AuthProvider(AuthService(apiKey: ''), SecureStorageService()),
          ),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    // Пустая форма: ошибки под полями, заказа нет.
    await tester.tap(find.textContaining('Подтвердить'));
    await tester.pumpAndSettle();
    expect(find.text('Введите имя'), findsOneWidget);
    expect(find.text('Введите телефон'), findsOneWidget);
    expect(orders.orders, isEmpty);

    // Заполняем: курьер выбран по умолчанию, нужен и адрес.
    await tester.enterText(find.widgetWithText(TextFormField, 'Имя'), 'Ия');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Телефон'),
      '+7 707 123 45 67',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Адрес доставки'),
      'Абая 10, кв 5',
    );
    await tester.tap(find.textContaining('Подтвердить'));
    await tester.pumpAndSettle();

    expect(orders.orders, hasLength(1));
    expect(orders.orders.first.deliveryFee, 1500);
    expect(cart.isEmpty, isTrue);
    expect(find.textContaining('done NX-'), findsOneWidget);
  });
}
