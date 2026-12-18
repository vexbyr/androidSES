import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../models/order.dart';
import '../../providers/order_provider.dart';
import '../../utils/format.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/product_card.dart';

/// «Мои заказы»: история из shared_preferences, новые сверху.
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().orders;
    return Scaffold(
      appBar: AppBar(title: const Text('Мои заказы')),
      body: orders.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Заказов пока нет',
              text: 'Оформите первый заказ — он появится здесь.',
              action: 'В каталог',
              onAction: () => context.go('/'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) => _OrderCard(order: orders[i]),
            ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        // Номер заказа не переносим посреди цифр — при нехватке места уменьшаем.
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(order.id, style: theme.textTheme.titleMedium),
        ),
        subtitle: Text(
          '${formatDate(order.createdAt)} · ${order.itemCount} шт.\n'
          '${order.method == DeliveryMethod.pickup ? 'Самовывоз' : 'Доставка'}',
        ),
        trailing: Text(formatPrice(order.total), style: priceStyle(context)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          for (final item in order.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${item.product.title}'
                      '${item.size == null ? '' : ' (${item.size})'} × ${item.quantity}',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(formatPrice(item.total)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
