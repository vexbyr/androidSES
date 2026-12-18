import 'product.dart';

/// Позиция корзины: товар + выбранный размер + количество.
/// Один товар в разных размерах — это разные позиции.
class CartItem {
  const CartItem({required this.product, this.size, this.quantity = 1});

  final Product product;
  final String? size;
  final int quantity;

  String get key => '${product.id}|${size ?? ''}';
  double get total => product.price * quantity;

  CartItem copyWith({int? quantity}) => CartItem(
    product: product,
    size: size,
    quantity: quantity ?? this.quantity,
  );

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: Product.fromJson(json['product'] as Map<String, dynamic>),
      size: json['size'] as String?,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'product': product.toJson(),
    'size': size,
    'quantity': quantity,
  };
}
