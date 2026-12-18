import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:narxoz_store/models/product.dart';
import 'package:narxoz_store/providers/cart_provider.dart';
import 'package:narxoz_store/services/storage_service.dart';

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

  test('корзина сохраняется и восстанавливается после «перезапуска»', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = CartProvider(storage: StorageService(prefs));
    first.add(_product('a', price: 18990), size: 'L');
    first.add(_product('a', price: 18990), size: 'L');
    await Future<void>.delayed(Duration.zero);

    // Новый провайдер на тех же prefs — как после перезапуска приложения.
    final second = CartProvider(storage: StorageService(prefs));
    expect(second.items.single.quantity, 2);
    expect(second.items.single.size, 'L');
    expect(second.totalPrice, 37980);
  });

  test('битые данные в prefs не роняют загрузку', () async {
    SharedPreferences.setMockInitialValues({'cart_items': '{не json'});
    final prefs = await SharedPreferences.getInstance();
    final cart = CartProvider(storage: StorageService(prefs));
    expect(cart.isEmpty, isTrue);
  });

  test('скидка, доставка и остаток до бесплатной доставки', () {
    final cart = CartProvider();
    cart.add(
      Product.fromJson({
        'id': 'z',
        'title': 'z',
        'price': 9000,
        'oldPrice': 10000,
        'stock': 5,
      }),
    );
    expect(cart.savings, 1000);
    expect(cart.deliveryFee, 1500);
    expect(cart.leftForFreeDelivery, 11000);

    cart.increment('z|');
    cart.increment('z|');
    expect(cart.totalPrice, 27000);
    expect(cart.deliveryFee, 0);
    expect(cart.leftForFreeDelivery, 0);
  });

  test('restore возвращает удалённую позицию на место', () {
    final cart = CartProvider();
    cart.add(_product('a'));
    cart.add(_product('b'));
    final removed = cart.items.first;
    cart.remove(removed.key);
    cart.restore(0, removed);
    expect(cart.items.first.key, removed.key);
    expect(cart.items, hasLength(2));
  });

  test('syncWith подменяет фото и цену свежими из каталога', () {
    final cart = CartProvider();
    cart.add(
      Product.fromJson({
        'id': 'h',
        'title': 'Худи',
        'price': 100,
        'stock': 5,
        'thumbnail': 'old.png',
      }),
    );
    cart.increment('h|');
    cart.syncWith([
      Product.fromJson({
        'id': 'h',
        'title': 'Худи',
        'price': 90,
        'stock': 1,
        'thumbnail': 'new.jpg',
      }),
    ]);
    expect(cart.items.single.product.thumbnail, 'new.jpg');
    expect(cart.items.single.quantity, 1); // не больше нового остатка
    expect(cart.totalPrice, 90);
  });

  test('hasUnavailable, если товар закончился после синхронизации', () {
    final cart = CartProvider();
    cart.add(
      Product.fromJson({'id': 'x', 'title': 'x', 'price': 1, 'stock': 3}),
    );
    expect(cart.hasUnavailable, isFalse);
    cart.syncWith([
      Product.fromJson({'id': 'x', 'title': 'x', 'price': 1, 'stock': 0}),
    ]);
    expect(cart.hasUnavailable, isTrue);
  });
}
