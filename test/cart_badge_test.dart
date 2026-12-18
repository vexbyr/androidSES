import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:narxoz_store/models/product.dart';
import 'package:narxoz_store/providers/cart_provider.dart';
import 'package:narxoz_store/widgets/cart_badge.dart';

void main() {
  testWidgets('бейдж корзины обновляется при добавлении товара', (
    tester,
  ) async {
    final cart = CartProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: cart,
        child: const MaterialApp(
          home: Scaffold(body: CartBadge(icon: Icon(Icons.shopping_cart))),
        ),
      ),
    );
    // Пустая корзина: бейдж скрыт.
    expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);

    final product = Product.fromJson({
      'id': 'a',
      'title': 'Худи',
      'price': 1000,
      'stock': 5,
    });
    cart.add(product);
    cart.add(product);
    await tester.pump();

    expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isTrue);
    expect(find.text('2'), findsOneWidget);
  });
}
