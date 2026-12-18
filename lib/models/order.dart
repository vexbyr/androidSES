import '../utils/constants.dart';
import 'cart_item.dart';

/// Способ получения заказа.
enum DeliveryMethod { pickup, courier }

/// Оформленный заказ. Хранится в истории (shared_preferences, jsonEncode).
class Order {
  const Order({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.customerName,
    required this.phone,
    required this.method,
    this.address = '',
  });

  final String id;
  final DateTime createdAt;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final String customerName;
  final String phone;
  final DeliveryMethod method;
  final String address;

  double get total => subtotal + deliveryFee;

  /// Единственное место, где считается доставка: самовывоз бесплатный,
  /// курьер — бесплатно от [kFreeDeliveryFrom], иначе [kDeliveryFee].
  static double deliveryFeeFor(double subtotal, DeliveryMethod method) {
    if (subtotal <= 0 || method == DeliveryMethod.pickup) return 0;
    return subtotal >= kFreeDeliveryFrom ? 0 : kDeliveryFee;
  }

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      items: (json['items'] as List<dynamic>? ?? const [])
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0,
      deliveryFee: (json['deliveryFee'] as num?)?.toDouble() ?? 0,
      customerName: json['customerName'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      method: json['method'] == 'courier'
          ? DeliveryMethod.courier
          : DeliveryMethod.pickup,
      address: json['address'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'createdAt': createdAt.toIso8601String(),
    'items': items.map((i) => i.toJson()).toList(),
    'subtotal': subtotal,
    'deliveryFee': deliveryFee,
    'customerName': customerName,
    'phone': phone,
    'method': method.name,
    'address': address,
  };
}
