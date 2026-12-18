import 'package:flutter_test/flutter_test.dart';
import 'package:narxoz_store/models/product.dart';

void main() {
  group('Product.fromJson', () {
    test('int-цена и int-oldPrice превращаются в double', () {
      final p = Product.fromJson({
        'id': 'nx001',
        'title': 'Худи',
        'price': 18990,
        'oldPrice': 22990,
        'rating': 5,
        'stock': 3,
      });
      expect(p.price, 18990.0);
      expect(p.oldPrice, 22990.0);
      expect(p.rating, 5.0);
      expect(p.hasDiscount, isTrue);
      expect(p.discountPercent, 17);
    });

    test('отсутствующие поля не роняют разбор', () {
      final p = Product.fromJson({'id': 'x', 'price': 100});
      expect(p.title, '');
      expect(p.images, isEmpty);
      expect(p.sizes, isEmpty);
      expect(p.oldPrice, isNull);
      expect(p.hasDiscount, isFalse);
      expect(p.inStock, isFalse);
    });

    test('thumbnail берётся из первой картинки, если не задан', () {
      final p = Product.fromJson({
        'id': 'x',
        'price': 1,
        'images': ['a.png', 'b.png'],
      });
      expect(p.thumbnail, 'a.png');
    });

    test('toJson и fromJson обратимы', () {
      final p = Product.fromJson({
        'id': 'nx002',
        'title': 'Футболка',
        'price': 7990,
        'sizes': ['S', 'M'],
        'images': ['a.png'],
        'stock': 5,
      });
      final copy = Product.fromJson(p.toJson());
      expect(copy.id, p.id);
      expect(copy.price, p.price);
      expect(copy.sizes, ['S', 'M']);
    });
  });
}
