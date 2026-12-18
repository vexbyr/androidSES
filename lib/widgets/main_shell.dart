import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'cart_badge.dart';

/// Каркас с нижней навигацией. Состояние каждой вкладки сохраняется (indexedStack).
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Цвет иконок статус-бара по теме: после экрана товара (там фото под
    // статус-баром и светлые иконки) они возвращаются тёмными в светлой теме.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: shell,
        // Подписи вкладок короткие и важные: не даём им переноситься при шрифте ×1.5.
        bottomNavigationBar: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: NavigationBar(
            selectedIndex: shell.currentIndex,
            // Повторное нажатие на активную вкладку возвращает на её корень.
            onDestinationSelected: (i) {
              // Подсказка «Добавлено в корзину» не должна закрывать «Итого».
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              shell.goBranch(i, initialLocation: i == shell.currentIndex);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined),
                selectedIcon: Icon(Icons.storefront),
                label: 'Каталог',
              ),
              NavigationDestination(
                icon: Icon(Icons.favorite_border),
                selectedIcon: Icon(Icons.favorite),
                label: 'Избранное',
              ),
              NavigationDestination(
                icon: CartBadge(icon: Icon(Icons.shopping_cart_outlined)),
                selectedIcon: CartBadge(icon: Icon(Icons.shopping_cart)),
                label: 'Корзина',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Профиль',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
