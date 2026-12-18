import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/favorites_provider.dart';

/// Сердечко «в избранное». select: перестраивается только при смене статуса этого товара.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<FavoritesProvider, bool>(
      (f) => f.isFavorite(productId),
    );
    return IconButton(
      tooltip: isFavorite ? 'Убрать из избранного' : 'В избранное',
      style: IconButton.styleFrom(
        backgroundColor: Theme.of(context).colorScheme.surface
            .withValues(alpha: 0.8),
      ),
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Colors.red : null,
      ),
      onPressed: () => context.read<FavoritesProvider>().toggle(productId),
    );
  }
}
