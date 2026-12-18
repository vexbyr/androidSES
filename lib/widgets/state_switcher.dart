import 'package:flutter/material.dart';

/// Плавная смена «загрузка → контент → ошибка».
/// Ключ [stateKey] говорит AnimatedSwitcher, что пришло другое состояние.
class StateSwitcher extends StatelessWidget {
  const StateSwitcher({super.key, required this.stateKey, required this.child});

  final Object stateKey;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: KeyedSubtree(key: ValueKey(stateKey), child: child),
    );
  }
}
