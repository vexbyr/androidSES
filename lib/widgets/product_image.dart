import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Фото товара: кэшируется на диске (повторно открывается и без сети),
/// пока грузится — мягкая подложка, при ошибке — значок.
class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url, this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Center(
        child: Icon(Icons.image_outlined, color: colors.outline, size: 32),
      ),
    );
    if (url.isEmpty) return placeholder;
    return CachedNetworkImage(
      imageUrl: url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      fadeInDuration: const Duration(milliseconds: 250),
      placeholder: (context, url) => placeholder,
      errorWidget: (context, url, error) => ColoredBox(
        color: colors.surfaceContainerHighest,
        child: Center(
          child: Icon(Icons.broken_image_outlined, color: colors.outline),
        ),
      ),
    );
  }
}
