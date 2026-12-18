import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/favorites_provider.dart';
import '../../providers/load_state.dart';
import '../../providers/product_provider.dart';
import '../../utils/format.dart';
import '../../widgets/error_view.dart';
import '../../widgets/favorite_button.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/product_card.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    // Если каталог ещё не загружен, подгружаем: избранное хранит только id.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final products = context.read<ProductProvider>();
      if (products.state == LoadState.idle) products.loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final products = context.watch<ProductProvider>();
    final favoriteIds = context.watch<FavoritesProvider>().ids;
    final favorites = products.products
        .where((p) => favoriteIds.contains(p.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Избранное')),
      body: SafeArea(
        child: switch (products.state) {
          LoadState.idle || LoadState.loading => const LoadingView(),
          LoadState.error => ErrorView(
            message: products.error,
            onRetry: () => context.read<ProductProvider>().loadProducts(),
          ),
          LoadState.success =>
            favorites.isEmpty
                ? const _EmptyFavorites()
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: cardAspectRatio(context),
                    ),
                    itemCount: favorites.length,
                    itemBuilder: (context, i) => ProductCard(
                      product: favorites[i],
                      topRight: FavoriteButton(productId: favorites[i].id),
                      onTap: () => context.push('/product/${favorites[i].id}'),
                    ),
                  ),
        },
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border, size: 64),
            SizedBox(height: 12),
            Text(
              'Пока ничего нет.\nНажмите на сердечко у товара.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
