import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/product_provider.dart';

/// Иконка для категории по её slug из базы.
IconData categoryIcon(String? slug) => switch (slug) {
  null => Icons.apps_rounded,
  'apparel' => Icons.checkroom_rounded,
  'accessories' => Icons.backpack_outlined,
  'stationery' => Icons.edit_note_rounded,
  'services' => Icons.school_outlined,
  _ => Icons.label_outline_rounded,
};

/// Горизонтальный ряд чипов с иконками: «Все» + категории из базы.
class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = context.select<ProductProvider, Map<String, String>>(
      (p) => p.categories,
    );
    final selected = context.select<ProductProvider, String?>(
      (p) => p.selectedCategory,
    );
    // Высота растёт вместе с размером шрифта, иначе чипы обрезаются.
    final height = MediaQuery.textScalerOf(context).scale(52).clamp(52.0, 96.0);
    return SizedBox(
      height: height,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        children: [
          _chip(context, null, 'Все', selected == null),
          for (final entry in categories.entries)
            _chip(context, entry.key, entry.value, selected == entry.key),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String? slug, String label, bool on) {
    final colors = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        avatar: Icon(
          categoryIcon(slug),
          size: 18,
          color: on ? colors.surface : colors.onSurface,
        ),
        label: Text(label),
        selected: on,
        onSelected: (_) => context.read<ProductProvider>().selectCategory(slug),
      ),
    );
  }
}
