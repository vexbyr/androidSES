import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/cart_provider.dart';

/// Иконка с числом товаров в корзине. select перестраивает только бейдж,
/// и только когда меняется количество. При добавлении бейдж «подпрыгивает».
class CartBadge extends StatefulWidget {
  const CartBadge({super.key, required this.icon});

  final Widget icon;

  @override
  State<CartBadge> createState() => _CartBadgeState();
}

class _CartBadgeState extends State<CartBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounce = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 1, end: 1.4), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.4, end: 1), weight: 60),
  ]).animate(CurvedAnimation(parent: _bounce, curve: Curves.easeOut));

  int? _lastCount;

  @override
  void dispose() {
    _bounce.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartProvider, int>((c) => c.totalCount);
    final last = _lastCount;
    if (last != null && count > last) {
      // Анимацию запускаем после кадра, а не посреди build.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _bounce.forward(from: 0);
      });
    }
    _lastCount = count;
    return ScaleTransition(
      scale: _scale,
      child: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        child: widget.icon,
      ),
    );
  }
}
