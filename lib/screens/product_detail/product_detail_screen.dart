import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/cart_provider.dart';
import '../../services/api_service.dart';
import '../../providers/load_state.dart';
import '../../providers/product_provider.dart';
import '../../utils/format.dart';
import '../../widgets/cart_badge.dart';
import '../../widgets/discount_badge.dart';
import '../../widgets/error_view.dart';
import '../../widgets/favorite_button.dart';
import '../../widgets/image_carousel.dart';
import '../../widgets/loading_view.dart';
import '../../widgets/product_card.dart';
import '../../widgets/rating_stars.dart';
import '../../widgets/state_switcher.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  LoadState _state = LoadState.loading;
  Product? _product;
  String _error = '';
  bool _offline = false;
  String? _selectedSize;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final provider = context.read<ProductProvider>();
    setState(() => _state = LoadState.loading);
    try {
      final product = await provider.findProduct(widget.productId);
      if (!mounted) return;
      setState(() {
        _product = product;
        _state = LoadState.success;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : 'Не удалось загрузить товар.';
        _offline = e is ApiException && e.offline;
        _state = LoadState.error;
      });
    }
  }

  void _back() => context.canPop() ? context.pop() : context.go('/');

  @override
  Widget build(BuildContext context) {
    // Товар из уже загруженного каталога показываем с первого кадра:
    // так у Hero-анимации есть целевая картинка и нет мигания спиннера.
    final cached = context.select<ProductProvider, Product?>(
      (p) => p.cachedProduct(widget.productId),
    );
    final product = _product ?? cached;
    // Системный жест «назад» при открытии по deep link ведёт на главную,
    // а не закрывает приложение.
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go('/');
      },
      child: Scaffold(
        // Фото уходит под прозрачную шапку — карусель на весь верх экрана.
        extendBodyBehindAppBar: product != null,
        appBar: AppBar(
          backgroundColor: product != null ? Colors.transparent : null,
          // Лёгкая тень сверху: при прокрутке текст не сливается
          // со статус-баром и круглыми кнопками.
          flexibleSpace: product == null
              ? null
              : DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.35),
                        Colors.black.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
          automaticallyImplyLeading: false,
          leading: _RoundButton(
            child: IconButton(
              tooltip: 'Назад',
              icon: const BackButtonIcon(),
              onPressed: _back,
            ),
          ),
          title: product == null ? const Text('Товар') : null,
          actions: [
            if (product != null)
              _RoundButton(child: FavoriteButton(productId: product.id)),
            _RoundButton(
              child: IconButton(
                tooltip: 'Корзина',
                icon: const CartBadge(icon: Icon(Icons.shopping_bag_outlined)),
                onPressed: () => context.go('/cart'),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        bottomNavigationBar: product == null
            ? null
            : _BottomBar(product: product, onAdd: () => _addToCart(product)),
        body: StateSwitcher(
          stateKey: product != null ? 'content' : _state,
          child: product != null
              ? _buildContent(context, product)
              : switch (_state) {
                  LoadState.idle || LoadState.loading => const LoadingView(),
                  LoadState.error => ErrorView(
                    message: _error,
                    offline: _offline,
                    onRetry: _load,
                  ),
                  LoadState.success => const Center(
                    child: Text('Товар не найден'),
                  ),
                },
        ),
      ),
    );
  }

  void _addToCart(Product product) {
    final messenger = ScaffoldMessenger.of(context);
    if (product.hasSizes && _selectedSize == null) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(const SnackBar(content: Text('Выберите размер')));
      return;
    }
    final added = context.read<CartProvider>().add(
      product,
      size: _selectedSize,
    );
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        // С кнопкой SnackBar по умолчанию не исчезает сам — закрываем через 4 с.
        persist: false,
        content: Text(added ? 'Добавлено' : 'Больше нет в наличии'),
        action: added
            ? SnackBarAction(
                label: 'Корзина',
                onPressed: () => context.go('/cart'),
              )
            : null,
      ),
    );
  }

  Widget _buildContent(BuildContext context, Product product) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // На планшете и в альбомной ориентации фото и описание рядом.
        final wide = constraints.maxWidth >= 700;
        final gallery = ImageCarousel(
          images: product.images.isEmpty ? [product.thumbnail] : product.images,
          heroTag: 'product-${product.id}',
        );
        final info = _Info(
          product: product,
          selectedSize: _selectedSize,
          onSize: (size) => setState(() => _selectedSize = size),
        );
        if (wide) {
          return SafeArea(
            bottom: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 64, 8, 16),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: AspectRatio(aspectRatio: 1, child: gallery),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 56),
                    child: info,
                  ),
                ),
              ],
            ),
          );
        }
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
                child: AspectRatio(aspectRatio: 4 / 5, child: gallery),
              ),
              info,
            ],
          ),
        );
      },
    );
  }
}

/// Круглая подложка под кнопки шапки: видны поверх любого фото.
class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.85),
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: child,
      ),
    );
  }
}

/// Всё под фото: название, цена, рейтинг, наличие, размеры, описание, «С этим покупают».
class _Info extends StatelessWidget {
  const _Info({
    required this.product,
    required this.selectedSize,
    required this.onSize,
  });

  final Product product;
  final String? selectedSize;
  final ValueChanged<String> onSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(product.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 10),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 6,
            children: [
              Text(
                formatPrice(product.price),
                style: priceStyle(
                  context,
                  large: true,
                )?.copyWith(color: colors.primary),
              ),
              if (product.hasDiscount) ...[
                Text(
                  formatPrice(product.oldPrice ?? 0),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                DiscountBadge(percent: product.discountPercent),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 8,
            children: [
              RatingStars(rating: product.rating),
              _StockLabel(stock: product.stock),
            ],
          ),
          if (product.hasSizes) ...[
            const SizedBox(height: 24),
            Text('Размер', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final size in product.sizes)
                  _SizeChip(
                    label: size,
                    selected: selectedSize == size,
                    onTap: () => onSize(size),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          Text('Описание', style: theme.textTheme.titleMedium),
          const SizedBox(height: 6),
          _ExpandableText(product.description),
          _Related(product: product),
        ],
      ),
    );
  }
}

/// «Осталось 3 шт.», когда товара мало, — подталкивает к покупке.
class _StockLabel extends StatelessWidget {
  const _StockLabel({required this.stock});

  final int stock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (text, color, icon) = switch (stock) {
      <= 0 => ('Нет в наличии', theme.colorScheme.error, Icons.block_rounded),
      <= 5 => (
        'Осталось $stock шт.',
        const Color(0xFFE07A00),
        Icons.local_fire_department_rounded,
      ),
      _ => ('В наличии', const Color(0xFF2E9D5B), Icons.check_circle_rounded),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: theme.textTheme.labelLarge?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// Чип размера: цвет и рамка плавно меняются при выборе.
class _SizeChip extends StatelessWidget {
  const _SizeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minWidth: 56, minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? colors.onSurface : colors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? colors.onSurface : colors.outlineVariant,
              width: 1.5,
            ),
          ),
          // Row(min) вместо alignment: чип по ширине текста, а не на всю строку.
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: (theme.textTheme.labelLarge ?? const TextStyle())
                    .copyWith(
                      color: selected ? colors.surface : colors.onSurface,
                    ),
                child: Text(label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Описание: три строки и «Читать далее», если текст длинный.
class _ExpandableText extends StatefulWidget {
  const _ExpandableText(this.text);

  final String text;

  @override
  State<_ExpandableText> createState() => _ExpandableTextState();
}

class _ExpandableTextState extends State<_ExpandableText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.45);
    final long = widget.text.length > 140;
    final collapsed = long && !_expanded;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          alignment: Alignment.topCenter,
          child: Text(
            widget.text,
            style: style,
            maxLines: collapsed ? 3 : null,
            overflow: collapsed ? TextOverflow.ellipsis : null,
          ),
        ),
        if (long)
          TextButton(
            style: TextButton.styleFrom(padding: EdgeInsets.zero),
            onPressed: () => setState(() => _expanded = !_expanded),
            child: Text(_expanded ? 'Свернуть' : 'Читать далее'),
          ),
      ],
    );
  }
}

/// «С этим покупают»: товары той же категории, горизонтальный список.
class _Related extends StatelessWidget {
  const _Related({required this.product});

  final Product product;

  static const double _width = 160;

  @override
  Widget build(BuildContext context) {
    final all = context.select<ProductProvider, List<Product>>(
      (p) => p.products,
    );
    final related = all
        .where((p) => p.category == product.category && p.id != product.id)
        .take(8)
        .toList();
    if (related.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        Text('С этим покупают', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        SizedBox(
          height: _width / cardAspectRatio(context),
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            // Карточки «уезжают» за край экрана — видно, что список листается.
            clipBehavior: Clip.none,
            itemCount: related.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, i) => SizedBox(
              width: _width,
              // Hero выключен: тот же товар может быть открыт под этим экраном.
              child: HeroMode(
                enabled: false,
                child: ProductCard(
                  product: related[i],
                  onTap: () => context.push('/product/${related[i].id}'),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Закреплённая нижняя панель: цена и большая кнопка «В корзину».
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.product, required this.onAdd});

  final Product product;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Цена',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    formatPrice(product.price),
                    maxLines: 1,
                    style: priceStyle(context),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: FilledButton.icon(
                  onPressed: product.inStock ? onAdd : null,
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: Text(
                    product.inStock ? 'В корзину' : 'Нет в наличии',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
