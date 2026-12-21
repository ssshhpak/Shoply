import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:price_compare/core/providers/app_providers.dart';
import 'package:price_compare/core/router/app_router.dart';
import 'package:price_compare/shared/widgets/product_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(favoritesProvider);
    final products = ref.watch(productsProvider);
    final currency = ref.watch(currencyProvider);
    return AppShell(index: 2, child: SafeArea(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children:[
      Padding(padding: const EdgeInsets.all(16), child: Text('Избранное', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800))),
      Expanded(child: products.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка: $e')),
        data: (all) {
          final saved = all.where((p) => ids.contains(p.id)).toList();
          if (saved.isEmpty) return const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.favorite_border, size: 64), SizedBox(height: 8), Text('Избранных товаров пока нет')]));
          return ListView(padding: const EdgeInsets.symmetric(horizontal: 12), children: [for (final p in saved) Stack(children:[ProductCard(product: p, currency: currency), if(p.hasRecentDrop) const Positioned(right:8,top:8,child:Chip(label: Text('Цена упала')))])]);
        },
      )),
    ])));
  }
}
