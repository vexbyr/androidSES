import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/cart/cart_screen.dart';
import '../screens/checkout/checkout_screen.dart';
import '../screens/checkout/order_success_screen.dart';
import '../screens/favorites/favorites_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/product_detail/product_detail_screen.dart';
import '../screens/settings/login_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../widgets/main_shell.dart';

final GlobalKey<NavigatorState> _rootKey = GlobalKey<NavigatorState>();

/// Маршруты приложения. Путь /product/:id совпадает с deep link
/// narxoz://store/product/:id (host "store" go_router отбрасывает).
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => MainShell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/', builder: (_, _) => const HomeScreen())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/favorites',
              builder: (_, _) => const FavoritesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/cart', builder: (_, _) => const CartScreen()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (_, _) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
    // Поверх нижней навигации: экран товара открывается на весь экран.
    GoRoute(
      path: '/product/:id',
      parentNavigatorKey: _rootKey,
      builder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        // Ключ по id: при новой ссылке на другой товар State создаётся заново.
        return ProductDetailScreen(key: ValueKey(id), productId: id);
      },
    ),
    GoRoute(
      path: '/checkout',
      parentNavigatorKey: _rootKey,
      builder: (_, _) => const CheckoutScreen(),
    ),
    GoRoute(
      path: '/order/:id',
      parentNavigatorKey: _rootKey,
      builder: (context, state) =>
          OrderSuccessScreen(orderId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: '/orders',
      parentNavigatorKey: _rootKey,
      builder: (_, _) => const OrdersScreen(),
    ),
    GoRoute(
      path: '/login',
      parentNavigatorKey: _rootKey,
      builder: (_, _) => const LoginScreen(),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(),
    body: const Center(child: Text('Страница не найдена')),
  ),
);
