import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// Бейдж «−12%»: жёлтый фон и тёмный текст читаются в обеих темах.
class DiscountBadge extends StatelessWidget {
  const DiscountBadge({super.key, required this.percent});

  final int percent;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: kAccentYellow,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          '\u2212$percent%',
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(color: kInk, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
