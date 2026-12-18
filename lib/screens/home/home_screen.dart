import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/load_state.dart';
import '../../providers/product_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/favorite_button.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    // read в обработчике, после первого кадра: build ещё не закончен.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<ProductProvider>();
      if (provider.state == LoadState.idle) provider.loadProducts();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final position = _scrollController.position;
    if (position.pixels > position.maxScrollExtent - 300) {
      context.read<ProductProvider>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Narxoz Store')),
      body: SafeArea(
        child: switch (provider.state) {
          LoadState.idle || LoadState.loading => const LoadingView(),
          LoadState.error => ErrorView(
            message: provider.error,
            onRetry: () => context.read<ProductProvider>().loadProducts(),
          ),
          LoadState.success => RefreshIndicator(
            onRefresh: () =>
                context.read<ProductProvider>().loadProducts(silent: true),
            child: CustomScrollView(
              controller: _scrollController,
              // Без этого на коротком списке нельзя потянуть для обновления.
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                if (provider.products.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: Text('Товаров пока нет')),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.all(12),
                    sliver: SliverGrid.builder(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 220,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.68,
                          ),
                      itemCount: provider.visibleProducts.length,
                      itemBuilder: (context, i) {
                        final product = provider.visibleProducts[i];
                        return ProductCard(
                          product: product,
                          topRight: FavoriteButton(productId: product.id),
                          onTap: () => context.push('/product/${product.id}'),
                        );
                      },
                    ),
                  ),
                if (provider.hasMore)
                  const SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  ),
              ],
            ),
          ),
        },
      ),
    );
  }
}
