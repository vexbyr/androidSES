import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// Рейтинг звёздами: целые, половинка и пустые звёзды + число.
class RatingStars extends StatelessWidget {
  const RatingStars({super.key, required this.rating, this.size = 18});

  final double rating;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 2,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            rating >= i
                ? Icons.star_rounded
                : rating >= i - 0.5
                ? Icons.star_half_rounded
                : Icons.star_outline_rounded,
            size: size,
            color: kAccentYellow,
          ),
        const SizedBox(width: 4),
        Text(rating.toStringAsFixed(1), style: theme.textTheme.labelLarge),
      ],
    );
  }
}
