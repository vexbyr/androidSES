/// Товар каталога. Цена приходит из JSON как int, поэтому везде читаем через num.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    this.oldPrice,
    this.rating = 0,
    this.stock = 0,
    this.thumbnail = '',
    this.images = const [],
    this.sizes = const [],
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double? oldPrice;
  final double rating;
  final int stock;
  final String thumbnail;
  final List<String> images;
  final List<String> sizes;

  bool get inStock => stock > 0;
  bool get hasDiscount => (oldPrice ?? 0) > price;
  bool get hasSizes => sizes.isNotEmpty;

  /// Скидка в процентах для бейджа.
  int get discountPercent {
    final old = oldPrice ?? 0;
    return old > price ? (((old - price) / old) * 100).round() : 0;
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    final images = List<String>.from(json['images'] ?? const []);
    final thumbnail = json['thumbnail'] as String? ?? '';
    return Product(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0,
      oldPrice: (json['oldPrice'] as num?)?.toDouble(),
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      thumbnail: thumbnail.isNotEmpty
          ? thumbnail
          : (images.isNotEmpty ? images.first : ''),
      images: images,
      sizes: List<String>.from(json['sizes'] ?? const []),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'category': category,
    'price': price,
    if (oldPrice != null) 'oldPrice': oldPrice,
    'rating': rating,
    'stock': stock,
    'thumbnail': thumbnail,
    'images': images,
    if (sizes.isNotEmpty) 'sizes': sizes,
  };
}
