import 'package:flutter_test/flutter_test.dart';
import 'package:narxoz_store/models/product.dart';
import 'package:narxoz_store/providers/cart_provider.dart';

Product _product(String id, {num price = 1000, int stock = 5}) =>
    Product.fromJson({'id': id, 'title': id, 'price': price, 'stock': stock});

void main() {
  test('add увеличивает количество и считает сумму', () {
    final cart = CartProvider();
    final hoodie = _product('a', price: 18990);
    cart.add(hoodie, size: 'M');
    cart.add(hoodie, size: 'M');
    cart.add(_product('b', price: 500));
    expect(cart.items.length, 2);
    expect(cart.totalCount, 3);
    expect(cart.totalPrice, 18990 * 2 + 500);
  });

  test('разные размеры — разные позиции', () {
    final cart = CartProvider();
    final hoodie = _product('a');
    cart.add(hoodie, size: 'M');
    cart.add(hoodie, size: 'L');
    expect(cart.items.length, 2);
  });

  test('decrement до нуля удаляет позицию', () {
    final cart = CartProvider();
    final p = _product('a');
    cart.add(p);
    cart.decrement('a|');
    expect(cart.isEmpty, isTrue);
  });

  test('количество не превышает остаток', () {
    final cart = CartProvider();
    final p = _product('a', stock: 2);
    expect(cart.add(p), isTrue);
    expect(cart.add(p), isTrue);
    expect(cart.add(p), isFalse);
    cart.increment('a|');
    expect(cart.totalCount, 2);
  });

  test('товар без остатка не добавляется', () {
    final cart = CartProvider();
    expect(cart.add(_product('a', stock: 0)), isFalse);
    expect(cart.isEmpty, isTrue);
  });

  test('remove и clear', () {
    final cart = CartProvider();
    cart.add(_product('a'));
    cart.add(_product('b'));
    cart.remove('a|');
    expect(cart.items.single.product.id, 'b');
    cart.clear();
    expect(cart.isEmpty, isTrue);
  });

  test('notifyListeners вызывается при изменении', () {
    final cart = CartProvider();
    var calls = 0;
    cart.addListener(() => calls++);
    cart.add(_product('a'));
    cart.increment('a|');
    cart.remove('a|');
    expect(calls, 3);
  });
}
