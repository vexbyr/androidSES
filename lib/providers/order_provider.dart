import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

/// История заказов. Как и корзина, читается при старте и пишется при каждом изменении.
class OrderProvider extends ChangeNotifier {
  OrderProvider({StorageService? storage, DateTime Function()? clock})
    : _storage = storage,
      _clock = clock ?? DateTime.now {
    _orders.addAll(storage?.loadOrders() ?? const []);
  }

  final StorageService? _storage;
  final DateTime Function() _clock;
  final List<Order> _orders = [];

  /// Новые заказы сверху.
  List<Order> get orders => List.unmodifiable(_orders);

  Order? byId(String id) {
    for (final o in _orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  /// Создаёт заказ из позиций корзины. Самовывоз всегда бесплатный,
  /// доставка — бесплатно от [kFreeDeliveryFrom].
  Order place({
    required List<CartItem> items,
    required String name,
    required String phone,
    required DeliveryMethod method,
    String address = '',
  }) {
    if (items.isEmpty) {
      throw ArgumentError('Нельзя оформить пустой заказ');
    }
    final now = _clock();
    final subtotal = items.fold<double>(0, (sum, i) => sum + i.total);
    final delivery =
        method == DeliveryMethod.pickup || subtotal >= kFreeDeliveryFrom
        ? 0.0
        : kDeliveryFee;
    final order = Order(
      // Номер из времени: короткий, уникальный для одного телефона.
      id: 'NX-${(now.millisecondsSinceEpoch % 1000000).toString().padLeft(6, '0')}',
      createdAt: now,
      items: List.of(items),
      subtotal: subtotal,
      deliveryFee: delivery,
      customerName: name.trim(),
      phone: phone.trim(),
      method: method,
      address: method == DeliveryMethod.courier ? address.trim() : '',
    );
    _orders.insert(0, order);
    _storage?.saveOrders(_orders).catchError((_) {});
    notifyListeners();
    return order;
  }
}
