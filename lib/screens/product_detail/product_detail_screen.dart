import 'package:flutter/material.dart';

import '../../utils/constants.dart';

import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/cart_provider.dart';
import '../../providers/load_state.dart';
import '../../providers/product_provider.dart';
import '../../utils/format.dart';
import '../../widgets/cart_badge.dart';
import '../../widgets/error_view.dart';
import '../../widgets/favorite_button.dart';
import '../../widgets/image_carousel.dart';
import '../../widgets/loading_view.dart';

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
        _error = e.toString();
        _state = LoadState.error;
      });
    }
  }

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
        appBar: AppBar(
          // При открытии по deep link стека нет: «назад» ведёт на главную.
          leading: IconButton(
            tooltip: 'Назад',
            icon: const BackButtonIcon(),
            onPressed: () => context.canPop() ? context.pop() : context.go('/'),
          ),
          title: Text(
            product?.title ?? 'Товар',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            if (product != null) FavoriteButton(productId: product.id),
            IconButton(
              tooltip: 'Корзина',
              icon: const CartBadge(icon: Icon(Icons.shopping_cart_outlined)),
              onPressed: () => context.go('/cart'),
            ),
          ],
        ),
        bottomNavigationBar: product == null
            ? null
            : _buildBottomBar(context, product),
        body: SafeArea(
          child: product != null
              ? _buildContent(context, product)
              : switch (_state) {
                  LoadState.idle || LoadState.loading => const LoadingView(),
                  LoadState.error => ErrorView(message: _error, onRetry: _load),
                  LoadState.success => const Center(
                    child: Text('Товар не найден'),
                  ),
                },
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, Product product) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: product.inStock ? () => _addToCart(product) : null,
            icon: const Icon(Icons.add_shopping_cart),
            label: Text(product.inStock ? 'В корзину' : 'Нет в наличии'),
          ),
        ),
      ),
    );
  }

  void _addToCart(Product product) {
    final messenger = ScaffoldMessenger.of(context);
    if (product.hasSizes && _selectedSize == null) {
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
        content: Text(added ? 'Добавлено в корзину' : 'Больше нет в наличии'),
        action: added
            ? SnackBarAction(
                label: 'Открыть',
                onPressed: () => context.go('/cart'),
              )
            : null,
      ),
    );
  }

  Widget _buildContent(BuildContext context, Product product) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        // На планшете и в альбомной ориентации фото и описание рядом.
        final wide = constraints.maxWidth >= 700;
        final gallery = ImageCarousel(
          images: product.images.isEmpty ? [product.thumbnail] : product.images,
          heroTag: 'product-${product.id}',
        );
        final info = _buildInfo(context, product, theme);
        if (wide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: AspectRatio(aspectRatio: 1, child: gallery)),
              Expanded(child: SingleChildScrollView(child: info)),
            ],
          );
        }
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(aspectRatio: 1, child: gallery),
              info,
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfo(BuildContext context, Product product, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(product.title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 4,
            children: [
              Text(
                formatPrice(product.price),
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (product.hasDiscount) ...[
                Text(
                  formatPrice(product.oldPrice ?? 0),
                  style: theme.textTheme.titleMedium?.copyWith(
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
                Chip(
                  label: Text('-${product.discountPercent}%'),
                  // Тёмный текст читается на жёлтом фоне в обеих темах.
                  labelStyle: const TextStyle(
                    color: Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                  backgroundColor: kAccentYellow,
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [
              const Icon(Icons.star, color: kAccentYellow, size: 20),
              Text(product.rating.toStringAsFixed(1)),
              const SizedBox(width: 12),
              Text(
                product.inStock
                    ? 'В наличии: ${product.stock}'
                    : 'Нет в наличии',
                style: TextStyle(
                  color: product.inStock ? null : theme.colorScheme.error,
                ),
              ),
            ],
          ),
          if (product.hasSizes) ...[
            const SizedBox(height: 16),
            Text('Размер', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final size in product.sizes)
                  ChoiceChip(
                    label: Text(size),
                    selected: _selectedSize == size,
                    onSelected: (_) => setState(() => _selectedSize = size),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text('Описание', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(product.description),
        ],
      ),
    );
  }
}
