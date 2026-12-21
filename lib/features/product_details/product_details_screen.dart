import 'package:cached_network_image/cached_network_image.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:price_compare/core/providers/app_providers.dart';
import 'package:price_compare/data/models/product.dart';

class ProductDetailsScreen extends ConsumerWidget {
  final String productId;
  const ProductDetailsScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(productsProvider);
    final stores = ref.watch(storesProvider);
    final currency = ref.watch(currencyProvider);
    final favorites = ref.watch(favoritesProvider);
    final shopping = ref.watch(shoppingProvider);
    return Scaffold(appBar: AppBar(title: const Text('О товаре')), body: async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Ошибка: $e')),
      data: (products) {
        final matches = products.where((p) => p.id == productId).toList();
        final product = matches.isEmpty ? null : matches.first;
        if (product == null) return const Center(child: Text('Товар не найден'));
        return stores.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Ошибка магазинов: $e')),
          data: (storeList) => ListView(padding: const EdgeInsets.all(16), children: [
            ClipRRect(borderRadius: BorderRadius.circular(20), child: CachedNetworkImage(imageUrl: product.imageUrl, height: 220, fit: BoxFit.cover)),
            const SizedBox(height: 16),
            Text(product.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(product.description),
            const SizedBox(height: 16),
            Text('Цены в магазинах', style: Theme.of(context).textTheme.titleLarge),
            for (final offer in product.offers)
              Builder(builder: (context) {
                final storeMatches = storeList.where((s) => s.id == offer.storeId).toList();
                final store = storeMatches.isEmpty ? null : storeMatches.first;
                final best = offer.price == product.bestPrice;
                return Card(color: best ? Theme.of(context).colorScheme.primaryContainer : null, child: ListTile(title: Text(store?.name ?? offer.storeId), subtitle: best ? const Text('Лучшая цена') : null, trailing: Text('${NumberFormat.decimalPattern('ru').format(offer.price)} $currency', style: const TextStyle(fontWeight: FontWeight.w800))));
              }),
            const SizedBox(height: 16),
            Text('История цены за 30 дней', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            SizedBox(height: 220, child: _PriceChart(product: product)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: FilledButton.icon(onPressed: () => ref.read(favoritesProvider.notifier).toggle(product.id), icon: Icon(favorites.contains(product.id) ? Icons.favorite : Icons.favorite_border), label: Text(favorites.contains(product.id) ? 'В избранном' : 'В избранное'))),
              const SizedBox(width: 8),
              Expanded(child: OutlinedButton.icon(onPressed: () => ref.read(shoppingProvider.notifier).toggle(product.id), icon: Icon(shopping.containsKey(product.id) ? Icons.check : Icons.add), label: const Text('В список'))),
            ]),
          ]),
        );
      },
    ));
  }
}

class _PriceChart extends StatelessWidget {
  final Product product;
  const _PriceChart({required this.product});
  @override
  Widget build(BuildContext context) {
    final points = product.bestOffer.history;
    if (points.isEmpty) return const Center(child: Text('Нет истории'));
    final spots = [for (var i = 0; i < points.length; i++) FlSpot(i.toDouble(), points[i].price.toDouble())];
    return LineChart(LineChartData(lineBarsData: [LineChartBarData(spots: spots, isCurved: true, barWidth: 3, dotData: const FlDotData(show: false)),], titlesData: const FlTitlesData(show: false), gridData: const FlGridData(show: true), borderData: FlBorderData(show: false)));
  }
}
