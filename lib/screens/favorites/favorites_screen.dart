import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/cart_provider.dart';
import '../../providers/favorites_provider.dart';
import '../../providers/load_state.dart';
import '../../providers/product_provider.dart';
import '../../utils/format.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_view.dart';
import '../../widgets/favorite_button.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/product_card.dart';
import '../../widgets/state_switcher.dart';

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

  /// Товар с размерами открываем (нужно выбрать размер), остальное — сразу в корзину.
  void _quickAdd(Product product) {
    if (product.hasSizes) {
      context.push('/product/${product.id}');
      return;
    }
    final added = context.read<CartProvider>().add(product);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(added ? 'Добавлено в корзину' : 'Больше нет в наличии'),
          // С кнопкой SnackBar по умолчанию не исчезает сам — закрываем через 4 с.
          persist: false,
          action: added
              ? SnackBarAction(
                  label: 'Корзина',
                  onPressed: () => context.go('/cart'),
                )
              : null,
        ),
      );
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
        child: StateSwitcher(
          stateKey: products.state,
          child: switch (products.state) {
            LoadState.idle || LoadState.loading => const LoadingView(),
            LoadState.error => ErrorView(
              message: products.error,
              offline: products.isOffline,
              onRetry: () => context.read<ProductProvider>().loadProducts(),
            ),
            LoadState.success =>
              favorites.isEmpty
                  ? EmptyState(
                      icon: Icons.favorite_border_rounded,
                      title: 'Здесь пока пусто',
                      text: 'Нажмите на сердечко у товара — он появится здесь.',
                      action: 'В каталог',
                      onAction: () => context.go('/'),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: 240,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: cardAspectRatio(context),
                      ),
                      itemCount: favorites.length,
                      itemBuilder: (context, i) => ProductCard(
                        product: favorites[i],
                        onQuickAdd: () => _quickAdd(favorites[i]),
                        topRight: FavoriteButton(productId: favorites[i].id),
                        onTap: () =>
                            context.push('/product/${favorites[i].id}'),
                      ),
                    ),
          },
        ),
      ),
    );
  }
}
