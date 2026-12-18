import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../providers/load_state.dart';
import '../../providers/product_provider.dart';
import '../../utils/debouncer.dart';
import '../../utils/format.dart';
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
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _debouncer = Debouncer();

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
    _debouncer.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String text) {
    // Фильтруем через 400 мс после последней набранной буквы.
    _debouncer.run(() => context.read<ProductProvider>().setQuery(text));
  }

  void _clearSearch() {
    _debouncer.dispose();
    _searchController.clear();
    context.read<ProductProvider>().setQuery('');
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
        child: Column(
          children: [
            _buildSearchField(),
            if (provider.state == LoadState.success) const _CategoryChips(),
            Expanded(child: _buildContent(provider)),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _searchController,
        builder: (context, value, _) => TextField(
          controller: _searchController,
          onChanged: _onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Поиск товаров',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Очистить',
                    icon: const Icon(Icons.close),
                    onPressed: _clearSearch,
                  ),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(28)),
            isDense: true,
          ),
        ),
      ),
    );
  }

  Widget _buildContent(ProductProvider provider) {
    return switch (provider.state) {
      LoadState.idle || LoadState.loading => const LoadingView(),
      LoadState.error => ErrorView(
        message: provider.error,
        onRetry: () => context.read<ProductProvider>().loadProducts(),
      ),
      LoadState.success => RefreshIndicator(
        onRefresh: () async {
          final messenger = ScaffoldMessenger.of(context);
          final products = context.read<ProductProvider>();
          await products.loadProducts(silent: true);
          // Старый список остаётся на экране, но об ошибке сообщаем явно.
          if (products.error.isNotEmpty) {
            messenger.hideCurrentSnackBar();
            messenger.showSnackBar(SnackBar(content: Text(products.error)));
          }
        },
        child: CustomScrollView(
          controller: _scrollController,
          // Без этого на коротком списке нельзя потянуть для обновления.
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (provider.filteredProducts.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Text(
                    provider.products.isEmpty
                        ? 'Товаров пока нет'
                        : 'Ничего не найдено',
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(12),
                sliver: SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: cardAspectRatio(context),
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
    };
  }
}

/// Горизонтальный ряд чипов: «Все» + категории из базы.
class _CategoryChips extends StatelessWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context) {
    final categories = context.select<ProductProvider, Map<String, String>>(
      (p) => p.categories,
    );
    final selected = context.select<ProductProvider, String?>(
      (p) => p.selectedCategory,
    );
    // Высота растёт вместе с размером шрифта, иначе чипы обрезаются.
    final height = MediaQuery.textScalerOf(context).scale(48).clamp(48.0, 84.0);
    return SizedBox(
      height: height,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Все'),
              selected: selected == null,
              onSelected: (_) =>
                  context.read<ProductProvider>().selectCategory(null),
            ),
          ),
          for (final entry in categories.entries)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(entry.value),
                selected: selected == entry.key,
                onSelected: (_) =>
                    context.read<ProductProvider>().selectCategory(entry.key),
              ),
            ),
        ],
      ),
    );
  }
}
