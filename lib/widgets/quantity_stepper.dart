import 'package:flutter/material.dart';

/// Кнопки − / + и количество между ними.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onDecrement,
    required this.onIncrement,
    this.canIncrement = true,
  });

  final int quantity;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final bool canIncrement;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          onPressed: onDecrement,
          icon: const Icon(Icons.remove),
          tooltip: 'Меньше',
          visualDensity: VisualDensity.compact,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 32),
          child: Text(
            '$quantity',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton.outlined(
          onPressed: canIncrement ? onIncrement : null,
          icon: const Icon(Icons.add),
          tooltip: 'Больше',
          visualDensity: VisualDensity.compact,
        ),
      ],
    );
  }
}
