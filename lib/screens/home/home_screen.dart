import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/load_state.dart';
import '../../providers/product_provider.dart';
import '../../utils/debouncer.dart';
import '../../utils/format.dart';
import '../../widgets/category_chips.dart';
import '../../widgets/error_view.dart';
import '../../widgets/fade_slide_in.dart';
import '../../widgets/favorite_button.dart';
import '../../widgets/product_card.dart';
import '../../widgets/promo_carousel.dart';
import '../../widgets/skeleton.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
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
    _searchFocus.dispose();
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

  Future<void> _onRefresh() async {
    final messenger = ScaffoldMessenger.of(context);
    final products = context.read<ProductProvider>();
    if (products.state != LoadState.success) {
      await products.loadProducts();
      return;
    }
    await products.loadProducts(silent: true);
    // Старый список остаётся на экране, но об ошибке сообщаем явно.
    if (products.error.isNotEmpty) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(products.error)));
    }
  }

  /// «+» на карточке: одежде нужен размер, поэтому её открываем на экране товара.
  void _quickAdd(Product product) {
    if (product.hasSizes) {
      context.push('/product/${product.id}');
      return;
    }
    final added = context.read<CartProvider>().add(product);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        // С кнопкой SnackBar по умолчанию не исчезает сам — закрываем через 4 с.
        persist: false,
        content: Text(added ? 'Добавлено в корзину' : 'Больше нет в наличии'),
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
    final provider = context.watch<ProductProvider>();
    final state = provider.state;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _onRefresh,
          child: CustomScrollView(
            controller: _scrollController,
            // Без этого на коротком списке нельзя потянуть для обновления.
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _Header(
                  loading:
                      state == LoadState.idle || state == LoadState.loading,
                  onSearch: _searchFocus.requestFocus,
                ),
              ),
              SliverToBoxAdapter(child: _buildSearchField()),
              ...switch (state) {
                // Loading state: skeleton-сетка + маленький спиннер в шапке.
                LoadState.idle ||
                LoadState.loading => [const ProductGridSkeleton()],
                LoadState.error => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorView(
                      message: provider.error,
                      offline: provider.isOffline,
                      onRetry: () =>
                          context.read<ProductProvider>().loadProducts(),
                    ),
                  ),
                ],
                LoadState.success => _buildSuccess(provider),
              },
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _searchController,
        builder: (context, value, _) => TextField(
          controller: _searchController,
          focusNode: _searchFocus,
          onChanged: _onSearchChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Худи, кружка, IELTS…',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Очистить',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: _clearSearch,
                  ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSuccess(ProductProvider provider) {
    // Витрина (баннер и хиты) — только без поиска и фильтра.
    final showcase =
        provider.query.trim().isEmpty && provider.selectedCategory == null;
    final products = provider.visibleProducts;
    return [
      if (showcase)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: PromoCarousel(
              onOpen: (promo) => context.read<ProductProvider>().selectCategory(
                promo.category,
              ),
            ),
          ),
        ),
      const SliverToBoxAdapter(child: CategoryChips()),
      if (showcase && provider.hits.isNotEmpty) ...[
        const SliverToBoxAdapter(child: _SectionTitle('Хиты')),
        SliverToBoxAdapter(
          child: _HitsList(products: provider.hits, onQuickAdd: _quickAdd),
        ),
      ],
      SliverToBoxAdapter(
        child: _SectionTitle(showcase ? 'Все товары' : 'Найдено'),
      ),
      if (provider.filteredProducts.isEmpty)
        SliverFillRemaining(
          hasScrollBody: false,
          child: _EmptyResult(
            text: provider.products.isEmpty
                ? 'Товаров пока нет'
                : 'Ничего не найдено',
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          sliver: SliverGrid.builder(
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 240,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: cardAspectRatio(context),
            ),
            itemCount: products.length,
            itemBuilder: (context, i) {
              final product = products[i];
              return FadeSlideIn(
                key: ValueKey(product.id),
                index: i,
                child: ProductCard(
                  product: product,
                  topRight: FavoriteButton(productId: product.id),
                  onTap: () => context.push('/product/${product.id}'),
                  onQuickAdd: () => _quickAdd(product),
                ),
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
      const SliverToBoxAdapter(child: SizedBox(height: 24)),
    ];
  }
}

/// Шапка: название, приветствие, спиннер при загрузке и кнопка поиска.
class _Header extends StatelessWidget {
  const _Header({required this.loading, required this.onSearch});

  final bool loading;
  final VoidCallback onSearch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final email = context.select<AuthProvider, String?>((a) => a.email);
    final greeting = email == null
        ? 'Мерч и сервисы кампуса'
        : 'Привет, ${email.split('@').first}!';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Narxoz Store',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (loading)
            const Padding(
              padding: EdgeInsets.all(12),
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          IconButton(
            tooltip: 'Поиск',
            onPressed: onSearch,
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }
}

/// Горизонтальный список «Хиты». Высота считается от ширины карточки и
/// масштаба шрифта, поэтому текст не обрезается при крупном шрифте.
class _HitsList extends StatelessWidget {
  const _HitsList({required this.products, required this.onQuickAdd});

  final List<Product> products;
  final ValueChanged<Product> onQuickAdd;

  static const double _width = 170;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _width / cardAspectRatio(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final product = products[i];
          return SizedBox(
            width: _width,
            // Тот же товар есть в общей сетке: выключаем Hero у хитов,
            // иначе будет два Hero с одинаковым тегом.
            child: HeroMode(
              enabled: false,
              child: ProductCard(
                product: product,
                topRight: FavoriteButton(productId: product.id),
                onTap: () => context.push('/product/${product.id}'),
                onQuickAdd: () => onQuickAdd(product),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _EmptyResult extends StatelessWidget {
  const _EmptyResult({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 56,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
        ],
      ),
    );
  }
}
