import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';

/// Иконка с числом товаров в корзине. select перестраивает только бейдж,
/// и только когда меняется количество.
class CartBadge extends StatelessWidget {
  const CartBadge({super.key, required this.icon});

  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartProvider, int>((c) => c.totalCount);
    return Badge(
      isLabelVisible: count > 0,
      label: Text(count > 99 ? '99+' : '$count'),
      child: icon,
    );
  }
}
