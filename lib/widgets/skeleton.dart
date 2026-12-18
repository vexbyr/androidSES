import 'package:flutter/material.dart';

import '../utils/format.dart';

/// Мигающая заглушка (shimmer) на месте будущего контента.
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({super.key, this.radius = 18, this.width, this.height});

  final double radius;
  final double? width;
  final double? height;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;
    return FadeTransition(
      opacity: Tween<double>(begin: 0.45, end: 1).animate(_controller),
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(widget.radius),
        ),
      ),
    );
  }
}

/// Loading state каталога: сетка skeleton-карточек той же формы, что и товары.
class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({super.key, this.count = 6});

  final int count;

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 240,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          childAspectRatio: cardAspectRatio(context),
        ),
        itemCount: count,
        itemBuilder: (context, i) => const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: SkeletonBox(radius: 22)),
            SizedBox(height: 10),
            SkeletonBox(height: 14, width: 120, radius: 6),
            SizedBox(height: 8),
            SkeletonBox(height: 18, width: 80, radius: 6),
          ],
        ),
      ),
    );
  }
}
