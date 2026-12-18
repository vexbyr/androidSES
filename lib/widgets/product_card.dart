import 'package:flutter/material.dart';

import '../utils/constants.dart';

import '../models/product.dart';
import '../utils/format.dart';
import 'product_image.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.topRight,
  });

  final Product product;
  final VoidCallback? onTap;

  /// Слот в правом верхнем углу фото (кнопка «в избранное»).
  final Widget? topRight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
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
                      child: _DiscountBadge(percent: product.discountPercent),
                    ),
                  if (topRight case final corner?)
                    Positioned(right: 4, top: 4, child: corner),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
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
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      if (product.hasDiscount)
                        Text(
                          formatPrice(product.oldPrice ?? 0),
                          style: theme.textTheme.bodySmall?.copyWith(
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

class _DiscountBadge extends StatelessWidget {
  const _DiscountBadge({required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: kAccentYellow,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '-$percent%',
        style: const TextStyle(
          color: Colors.black,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
