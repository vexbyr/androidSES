import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/cart_item.dart';
import '../../providers/cart_provider.dart';
import '../../utils/constants.dart';
import '../../utils/format.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/product_card.dart';
import '../../widgets/product_image.dart';
import '../../widgets/quantity_stepper.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  /// Свайп удаляет позицию, а в SnackBar можно её вернуть.
  void _onDismissed(BuildContext context, int index, CartItem item) {
    final cart = context.read<CartProvider>();
    cart.remove(item.key);
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('«${item.product.title}» удалён'),
        // С кнопкой SnackBar по умолчанию не исчезает сам — закрываем через 4 с.
        persist: false,
        action: SnackBarAction(
          label: 'Отменить',
          onPressed: () => cart.restore(index, item),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Корзина'),
        actions: [
          if (!cart.isEmpty)
            IconButton(
              tooltip: 'Очистить',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () => context.read<CartProvider>().clear(),
            ),
        ],
      ),
      bottomNavigationBar: cart.isEmpty
          ? null
          : _CheckoutBar(total: cart.totalPrice + cart.deliveryFee),
      body: cart.isEmpty
          ? EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: 'Корзина пуста',
              text: 'Добавьте худи, кружку или курс — и они появятся здесь.',
              action: 'В каталог',
              onAction: () => context.go('/'),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              children: [
                for (final (i, item) in cart.items.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Dismissible(
                      key: ValueKey(item.key),
                      direction: DismissDirection.endToStart,
                      background: const _DeleteBackground(),
                      onDismissed: (_) => _onDismissed(context, i, item),
                      child: _CartTile(item: item),
                    ),
                  ),
                const SizedBox(height: 4),
                const _FreeDeliveryProgress(),
                const SizedBox(height: 12),
                const _Summary(),
              ],
            ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.error,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(right: 24),
          child: Icon(Icons.delete_outline_rounded, color: colors.onError),
        ),
      ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.item});

  final CartItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Миниатюра растёт вместе с размером шрифта, но не больше 120.
    final thumb = MediaQuery.textScalerOf(context).scale(84).clamp(84.0, 120.0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ColoredBox(
                color: theme.colorScheme.surfaceContainer,
                child: SizedBox(
                  width: thumb,
                  height: thumb,
                  child: ProductImage(url: item.product.thumbnail),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  if (item.size != null)
                    Text(
                      'Размер: ${item.size}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Text(formatPrice(item.total), style: priceStyle(context)),
                  Row(
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: QuantityStepper(
                            quantity: item.quantity,
                            canIncrement: item.quantity < item.product.stock,
                            onDecrement: () => context
                                .read<CartProvider>()
                                .decrement(item.key),
                            onIncrement: () => context
                                .read<CartProvider>()
                                .increment(item.key),
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Удалить',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () =>
                            context.read<CartProvider>().remove(item.key),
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

/// Прогресс-бар «до бесплатной доставки осталось …».
class _FreeDeliveryProgress extends StatelessWidget {
  const _FreeDeliveryProgress();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final left = context.select<CartProvider, double>(
      (c) => c.leftForFreeDelivery,
    );
    final done = left <= 0;
    const green = Color(0xFF2E9D5B);
    return Card(
      color: theme.colorScheme.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  done
                      ? Icons.local_shipping_rounded
                      : Icons.local_shipping_outlined,
                  color: done ? green : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    done
                        ? 'Доставка бесплатная'
                        : 'До бесплатной доставки осталось ${formatPrice(left)}',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: 1 - left / kFreeDeliveryFrom),
                duration: const Duration(milliseconds: 400),
                builder: (context, value, _) => LinearProgressIndicator(
                  value: value.clamp(0, 1),
                  minHeight: 8,
                  color: done ? green : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Итоги: товары по старым ценам, скидка, доставка, итого.
class _Summary extends StatelessWidget {
  const _Summary();

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final theme = Theme.of(context);
    final delivery = cart.deliveryFee;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Row(
              'Товары (${cart.totalCount} шт.)',
              formatPrice(cart.totalPrice + cart.savings),
            ),
            if (cart.savings > 0)
              _Row(
                'Скидка',
                '\u2212${formatPrice(cart.savings)}',
                color: theme.colorScheme.primary,
              ),
            _Row(
              'Доставка курьером',
              delivery == 0 ? 'Бесплатно' : formatPrice(delivery),
            ),
            Text(
              'Самовывоз в кампусе — всегда бесплатно',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const Divider(height: 24),
            _Row('Итого', formatPrice(cart.totalPrice + delivery), bold: true),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.bold = false, this.color});

  final String label;
  final String value;
  final bool bold;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(label, style: bold ? text.titleMedium : text.bodyLarge),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            // Сумма в одну строку: при нехватке места уменьшается, а не переносится.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                maxLines: 1,
                style: (bold ? priceStyle(context) : text.bodyLarge)?.copyWith(
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckoutBar extends StatelessWidget {
  const _CheckoutBar({required this.total});

  final double total;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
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
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: FilledButton(
            onPressed: () => context.push('/checkout'),
            child: Text(
              'Оформить заказ · ${formatPrice(total)}',
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
