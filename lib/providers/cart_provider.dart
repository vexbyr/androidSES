import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/cart_item.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';

class CartProvider extends ChangeNotifier {
  /// [storage] необязателен: без него корзина живёт только в памяти (так проще тестировать).
  CartProvider({StorageService? storage}) : _storage = storage {
    // Восстанавливаем корзину сразу в конструкторе, до первого кадра.
    _items.addAll(storage?.loadCart() ?? const []);
  }

  final StorageService? _storage;
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;

  /// Сумма количеств: именно она в бейдже корзины.
  int get totalCount => _items.fold(0, (sum, i) => sum + i.quantity);
  double get totalPrice => _items.fold(0, (sum, i) => sum + i.total);

  /// Есть позиции, которых на складе меньше, чем в корзине (например,
  /// товар закончился после обновления каталога) — такой заказ не оформляем.
  bool get hasUnavailable => _items.any((i) => i.quantity > i.product.stock);

  /// Сколько покупатель экономит на скидках (по старым ценам).
  double get savings => _items.fold(0, (sum, i) {
    final old = i.product.oldPrice ?? i.product.price;
    return sum + math.max(0, old - i.product.price) * i.quantity;
  });

  /// Стоимость курьерской доставки (самовывоз всегда бесплатный).
  double get deliveryFee =>
      Order.deliveryFeeFor(totalPrice, DeliveryMethod.courier);

  /// Сколько осталось добрать до бесплатной доставки.
  double get leftForFreeDelivery => math.max(0, kFreeDeliveryFrom - totalPrice);

  /// Добавляет товар. Количество не превышает остаток на складе.
  /// Возвращает false, если товара больше нет в наличии.
  bool add(Product product, {String? size}) {
    if (!product.inStock) return false;
    final key = '${product.id}|${size ?? ''}';
    final index = _items.indexWhere((i) => i.key == key);
    if (index == -1) {
      _items.add(CartItem(product: product, size: size));
    } else if (_items[index].quantity < product.stock) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + 1,
      );
    } else {
      return false;
    }
    _changed();
    return true;
  }

  void increment(String key) {
    final index = _items.indexWhere((i) => i.key == key);
    if (index == -1) return;
    final item = _items[index];
    if (item.quantity >= item.product.stock) return;
    _items[index] = item.copyWith(quantity: item.quantity + 1);
    _changed();
  }

  /// Уменьшает количество; при нуле позиция удаляется.
  void decrement(String key) {
    final index = _items.indexWhere((i) => i.key == key);
    if (index == -1) return;
    final item = _items[index];
    if (item.quantity <= 1) {
      _items.removeAt(index);
    } else {
      _items[index] = item.copyWith(quantity: item.quantity - 1);
    }
    _changed();
  }

  void remove(String key) {
    _items.removeWhere((i) => i.key == key);
    _changed();
  }

  /// Подменяет сохранённые копии товаров свежими из каталога (фото, цена,
  /// остаток). Количество не больше нового остатка; закончившиеся не трогаем.
  void syncWith(List<Product> catalog) {
    final byId = {for (final p in catalog) p.id: p};
    var changed = false;
    for (var i = 0; i < _items.length; i++) {
      final fresh = byId[_items[i].product.id];
      if (fresh == null || identical(fresh, _items[i].product)) continue;
      final qty = fresh.stock > 0
          ? _items[i].quantity.clamp(1, fresh.stock)
          : _items[i].quantity;
      _items[i] = CartItem(product: fresh, size: _items[i].size, quantity: qty);
      changed = true;
    }
    if (changed) _changed();
  }

  /// Возвращает позицию на прежнее место (кнопка «Отменить» после свайпа).
  void restore(int index, CartItem item) {
    _items.insert(index.clamp(0, _items.length), item);
    _changed();
  }

  void clear() {
    _items.clear();
    _changed();
  }

  /// Каждое изменение сразу пишем на диск, чтобы корзина пережила перезапуск.
  void _changed() {
    _storage?.saveCart(_items).catchError((_) {});
    notifyListeners();
  }
}
