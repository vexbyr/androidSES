import 'package:flutter/material.dart';

import '../models/product.dart';
import '../utils/constants.dart';
import '../utils/format.dart';
import 'discount_badge.dart';
import 'pressable.dart';
import 'product_image.dart';

/// Карточка товара в сетке: фото на светлой подложке, сердечко, скидка,
/// название в две строки, цена и кнопка «+» быстрого добавления.
class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.topRight,
    this.onQuickAdd,
  });

  final Product product;
  final VoidCallback? onTap;

  /// Слот в правом верхнем углу фото (кнопка «в избранное»).
  final Widget? topRight;

  /// Нажатие на «+». Если null, кнопка не показывается.
  final VoidCallback? onQuickAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Pressable(
      onTap: onTap,
      child: Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: ColoredBox(
                    color: colors.surfaceContainer,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // Тот же tag используется на экране товара: так работает Hero.
                        Hero(
                          tag: 'product-${product.id}',
                          child: ProductImage(url: product.thumbnail),
                        ),
                        if (!product.inStock)
                          ColoredBox(
                            color: Colors.black54,
                            child: Center(
                              child: Text(
                                'Нет в наличии',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        if (product.hasDiscount)
                          Positioned(
                            left: 8,
                            top: 8,
                            child: DiscountBadge(
                              percent: product.discountPercent,
                            ),
                          ),
                        if (topRight case final corner?)
                          Positioned(right: 2, top: 2, child: corner),
                        if (onQuickAdd case final add? when product.inStock)
                          Positioned(
                            right: 6,
                            bottom: 6,
                            child: IconButton.filled(
                              tooltip: 'Быстро в корзину',
                              onPressed: add,
                              style: IconButton.styleFrom(
                                backgroundColor: colors.onSurface,
                                foregroundColor: colors.surface,
                              ),
                              icon: const Icon(Icons.add),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Невидимый текст на две строки резервирует высоту при любом
                  // масштабе шрифта: фото во всех карточках одинакового размера.
                  Stack(
                    children: [
                      Opacity(
                        opacity: 0,
                        child: Text(
                          'A\nA',
                          maxLines: 2,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      Text(
                        product.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      Text(
                        formatPrice(product.price),
                        style: priceStyle(context),
                      ),
                      if (product.hasDiscount)
                        Text(
                          formatPrice(product.oldPrice ?? 0),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Цена жирным шрифтом Unbounded (в нём есть знак ₸).
TextStyle? priceStyle(BuildContext context, {bool large = false}) {
  final text = Theme.of(context).textTheme;
  return (large ? text.headlineSmall : text.titleSmall)?.copyWith(
    fontFamily: kFontDisplay,
    fontWeight: FontWeight.w700,
  );
}
