import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:narxoz_store/models/cart_item.dart';
import 'package:narxoz_store/models/order.dart';
import 'package:narxoz_store/models/product.dart';
import 'package:narxoz_store/providers/order_provider.dart';
import 'package:narxoz_store/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

Product _product(String id, num price) =>
    Product.fromJson({'id': id, 'title': id, 'price': price, 'stock': 10});

final _time = DateTime(2026, 12, 18, 12, 30);

void main() {
  test('самовывоз бесплатный, заказ сверху истории', () {
    final orders = OrderProvider(clock: () => _time);
    final order = orders.place(
      items: [CartItem(product: _product('a', 5000), quantity: 2)],
      name: ' Айгерим ',
      phone: '+7 707 123 45 67',
      method: DeliveryMethod.pickup,
    );
    expect(order.subtotal, 10000);
    expect(order.deliveryFee, 0);
    expect(order.total, 10000);
    expect(order.customerName, 'Айгерим');
    expect(order.id, startsWith('NX-'));
    expect(orders.orders.first, same(order));
  });

  test('доставка платная до 20 000 ₸ и бесплатная от 20 000 ₸', () {
    final orders = OrderProvider(clock: () => _time);
    final cheap = orders.place(
      items: [CartItem(product: _product('a', 5000))],
      name: 'Ия',
      phone: '87071234567',
      method: DeliveryMethod.courier,
      address: 'Абая 10',
    );
    expect(cheap.deliveryFee, 1500);
    expect(cheap.total, 6500);

    final big = orders.place(
      items: [CartItem(product: _product('b', 21000))],
      name: 'Ия',
      phone: '87071234567',
      method: DeliveryMethod.courier,
      address: 'Абая 10',
    );
    expect(big.deliveryFee, 0);
  });

  test('пустой заказ оформить нельзя', () {
    expect(
      () => OrderProvider().place(
        items: const [],
        name: 'Ия',
        phone: '87071234567',
        method: DeliveryMethod.pickup,
      ),
      throwsArgumentError,
    );
  });

  test('история заказов переживает перезапуск', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final first = OrderProvider(
      storage: StorageService(prefs),
      clock: () => _time,
    );
    first.place(
      items: [CartItem(product: _product('a', 3000), size: 'M')],
      name: 'Данияр',
      phone: '+77071234567',
      method: DeliveryMethod.pickup,
    );
    await Future<void>.delayed(Duration.zero);

    final second = OrderProvider(storage: StorageService(prefs));
    expect(second.orders, hasLength(1));
    final restored = second.orders.first;
    expect(restored.customerName, 'Данияр');
    expect(restored.items.first.size, 'M');
    expect(restored.createdAt, _time);
    expect(second.byId(restored.id), isNotNull);
  });

  test('битый JSON истории не роняет приложение', () async {
    SharedPreferences.setMockInitialValues({'orders': '{не json'});
    final prefs = await SharedPreferences.getInstance();
    expect(OrderProvider(storage: StorageService(prefs)).orders, isEmpty);
  });

  test('deliveryFeeFor: самовывоз 0, курьер 1500 до порога и 0 от порога', () {
    expect(Order.deliveryFeeFor(5000, DeliveryMethod.pickup), 0);
    expect(Order.deliveryFeeFor(5000, DeliveryMethod.courier), 1500);
    expect(Order.deliveryFeeFor(20000, DeliveryMethod.courier), 0);
    expect(Order.deliveryFeeFor(0, DeliveryMethod.courier), 0);
  });

  test('одна битая запись не стирает остальную историю', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);
    final good = OrderProvider(clock: () => _time).place(
      items: [CartItem(product: _product('a', 3000))],
      name: 'Ия',
      phone: '87071234567',
      method: DeliveryMethod.pickup,
    );
    await prefs.setString(
      'orders',
      '[${'{"items": 5}'}, ${jsonEncode(good.toJson())}]',
    );
    final orders = storage.loadOrders();
    expect(orders.map((o) => o.id), contains(good.id));
  });

  test('номера заказов разные даже с разницей в сутки', () {
    var t = DateTime(2026, 12, 18);
    final orders = OrderProvider(clock: () => t);
    final items = [CartItem(product: _product('a', 1000))];
    final a = orders.place(
      items: items,
      name: 'Ия',
      phone: '87071234567',
      method: DeliveryMethod.pickup,
    );
    t = t.add(const Duration(milliseconds: 100000000)); // ~27,8 ч
    final b = orders.place(
      items: items,
      name: 'Ия',
      phone: '87071234567',
      method: DeliveryMethod.pickup,
    );
    expect(a.id, isNot(b.id));
  });
}
