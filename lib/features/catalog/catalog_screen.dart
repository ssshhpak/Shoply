import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:price_compare/core/providers/app_providers.dart';
import 'package:price_compare/core/router/app_router.dart';
import 'package:price_compare/shared/widgets/product_card.dart';

class CatalogScreen extends ConsumerStatefulWidget {
  const CatalogScreen({super.key});
  @override
  ConsumerState<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends ConsumerState<CatalogScreen> {
  String category = 'Все';
  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    final currency = ref.watch(currencyProvider);
    return AppShell(index: 1, child: SafeArea(child: products.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Ошибка каталога: $e')),
      data: (all) {
        final categories = ['Все', ...all.map((p) => p.category).toSet()];
        final filtered = category == 'Все' ? all : all.where((p) => p.category == category).toList();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.fromLTRB(16,16,16,8), child: Text('Каталог', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800))),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: Text('Открытый каталог товаров. Цены — сохранённый рыночный снимок и могут отличаться в конкретном магазине.', style: Theme.of(context).textTheme.bodySmall)),
          const SizedBox(height: 12),
          SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), child: Row(children: [for (final c in categories) Padding(padding: const EdgeInsets.only(right:8), child: ChoiceChip(label: Text(c), selected: category == c, onSelected: (_) => setState(() => category = c)))])),
          const SizedBox(height: 8),
          Expanded(child: ListView(padding: const EdgeInsets.symmetric(horizontal: 12), children: [for (final p in filtered) ProductCard(product: p, currency: currency)])),
        ]);
      },
    )));
  }
}
