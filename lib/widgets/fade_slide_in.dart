import 'package:flutter/material.dart';

/// Карточка «всплывает» снизу с задержкой по индексу — эффект лесенки.
/// Без таймеров: задержка задаётся через Interval внутри общей длительности.
class FadeSlideIn extends StatelessWidget {
  const FadeSlideIn({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Лесенка только для первых 8 позиций, дальше — сразу.
    final step = index.clamp(0, 8);
    final total = 320 + step * 60;
    final start = step * 60 / total;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - t)),
          child: child,
        ),
      ),
    );
  }
}
