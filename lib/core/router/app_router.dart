import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:price_compare/features/home/home_screen.dart';
import 'package:price_compare/features/search/search_screen.dart';
import 'package:price_compare/features/product_details/product_details_screen.dart';
import 'package:price_compare/features/favorites/favorites_screen.dart';
import 'package:price_compare/features/shopping_list/shopping_list_screen.dart';
import 'package:price_compare/features/settings/settings_screen.dart';
import 'package:price_compare/features/catalog/catalog_screen.dart';
import 'package:price_compare/features/account/account_screen.dart';
import 'package:price_compare/features/account/auth_screen.dart';
import 'package:hive_flutter/hive_flutter.dart';

final appRouter = GoRouter(
  initialLocation: '/auth',
  redirect: (context, state) {
    final box = Hive.box('settings');
    final loggedIn = box.get('loggedIn', defaultValue: false) as bool;
    final isAuthRoute = state.matchedLocation == '/auth';
    if (!loggedIn && !isAuthRoute) return '/auth';
    if (loggedIn && isAuthRoute) return '/home';
    return null;
  },
  routes: [
    GoRoute(path: '/auth', builder: (_, __) => const AuthScreen()),
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/catalog', builder: (_, __) => const CatalogScreen()),
    GoRoute(path: '/search', builder: (_, state) => SearchScreen(initialQuery: state.uri.queryParameters['q'])),
    GoRoute(path: '/product/:id', builder: (_, state) => ProductDetailsScreen(productId: state.pathParameters['id']!)),
    GoRoute(path: '/favorites', builder: (_, __) => const FavoritesScreen()),
    GoRoute(path: '/shopping', builder: (_, __) => const ShoppingListScreen()),
    GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    GoRoute(path: '/account', builder: (_, __) => const AccountScreen()),
  ],
);

class AppShell extends StatelessWidget {
  final Widget child;
  final int index;
  const AppShell({super.key, required this.child, required this.index});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (i) => context.go(const ['/home', '/catalog', '/favorites', '/shopping', '/settings'][i]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Главная'),
          NavigationDestination(icon: Icon(Icons.grid_view_outlined), selectedIcon: Icon(Icons.grid_view), label: 'Каталог'),
          NavigationDestination(icon: Icon(Icons.favorite_outline), selectedIcon: Icon(Icons.favorite), label: 'Избранное'),
          NavigationDestination(icon: Icon(Icons.shopping_basket_outlined), selectedIcon: Icon(Icons.shopping_basket), label: 'Покупки'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Настройки'),
        ],
      ),
    );
  }
}
