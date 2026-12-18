import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../screens/cart/cart_screen.dart';
import '../screens/checkout/checkout_screen.dart';
import '../screens/checkout/order_success_screen.dart';
import '../screens/favorites/favorites_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/orders/orders_screen.dart';
import '../screens/product_detail/product_detail_screen.dart';
import '../screens/profile/login_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../widgets/main_shell.dart';

/// Экраны поверх вкладок въезжают справа с лёгким затуханием.
/// Hero работает и с такой страницей: это тоже PageRoute.
CustomTransitionPage<void> _slidePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(
            begin: const Offset(0.12, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Экран «Заказ оформлен» просто проявляется.
CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionsBuilder: (context, animation, secondary, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}

final GlobalKey<NavigatorState> _rootKey = GlobalKey<NavigatorState>();

/// Маршруты приложения. Путь /product/:id совпадает с deep link
/// narxoz://store/product/:id (host "store" go_router отбрасывает).
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/',
  routes: [
    StatefulShellRoute(
      builder: (context, state, shell) => MainShell(shell: shell),
      // Неактивные вкладки остаются в дереве. Отключаем в них Hero, иначе
      // один товар в Каталоге и в Избранном даст два Hero с одинаковым тегом.
      navigatorContainerBuilder: (context, shell, children) => IndexedStack(
        index: shell.currentIndex,
        children: [
          for (final (i, child) in children.indexed)
            HeroMode(
              enabled: i == shell.currentIndex,
              child: TickerMode(enabled: i == shell.currentIndex, child: child),
            ),
        ],
      ),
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
            GoRoute(path: '/profile', builder: (_, _) => const ProfileScreen()),
          ],
        ),
      ],
    ),
    // Поверх нижней навигации: экран товара открывается на весь экран.
    GoRoute(
      path: '/product/:id',
      parentNavigatorKey: _rootKey,
      pageBuilder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        // Ключ по id: при новой ссылке на другой товар State создаётся заново.
        return _slidePage(
          state,
          ProductDetailScreen(key: ValueKey(id), productId: id),
        );
      },
    ),
    GoRoute(
      path: '/checkout',
      parentNavigatorKey: _rootKey,
      pageBuilder: (_, state) => _slidePage(state, const CheckoutScreen()),
    ),
    GoRoute(
      path: '/order/:id',
      parentNavigatorKey: _rootKey,
      pageBuilder: (context, state) => _fadePage(
        state,
        OrderSuccessScreen(orderId: state.pathParameters['id'] ?? ''),
      ),
    ),
    GoRoute(
      path: '/orders',
      parentNavigatorKey: _rootKey,
      pageBuilder: (_, state) => _slidePage(state, const OrdersScreen()),
    ),
    GoRoute(
      path: '/login',
      parentNavigatorKey: _rootKey,
      pageBuilder: (_, state) => _slidePage(state, const LoginScreen()),
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    appBar: AppBar(),
    body: const Center(child: Text('Страница не найдена')),
  ),
);
