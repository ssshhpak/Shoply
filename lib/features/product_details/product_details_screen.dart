import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:price_compare/core/providers/app_providers.dart';
import 'package:price_compare/data/models/product.dart';
import 'package:price_compare/shared/widgets/product_card.dart';

class ProductDetailsScreen extends ConsumerWidget {
  final String productId;

  const ProductDetailsScreen({super.key, required this.productId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    final stores = ref.watch(storesProvider);
    final currency = ref.watch(currencyProvider);
    final favorites = ref.watch(favoritesProvider);
    final shopping = ref.watch(shoppingProvider);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Карточка товара'),
        actions: [
          IconButton(
            tooltip: favorites.contains(productId) ? 'Убрать из избранного' : 'В избранное',
            onPressed: () => ref.read(favoritesProvider.notifier).toggle(productId),
            icon: Icon(favorites.contains(productId) ? Icons.favorite_rounded : Icons.favorite_border_rounded),
          ),
          const SizedBox(width: 5),
        ],
      ),
      body: products.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Не удалось загрузить товар: $error')),
        data: (items) {
          final matches = items.where((item) => item.id == productId).toList();
          if (matches.isEmpty) return const Center(child: Text('Товар не найден'));
          final product = matches.first;
          return stores.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('Не удалось загрузить магазины: $error')),
            data: (storeList) => ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                Stack(
                  children: [
                    ProductImage(
                      imageUrl: product.imageUrl,
                      width: double.infinity,
                      height: 284,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    Positioned(
                      left: 13,
                      bottom: 13,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                        decoration: BoxDecoration(color: colors.surface.withAlpha(235), borderRadius: BorderRadius.circular(14)),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.storefront_rounded, size: 15, color: colors.primary),
                            const SizedBox(width: 5),
                            Text(product.offers.length.toString() + ' магазина', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(product.category.toUpperCase(), style: TextStyle(color: colors.primary, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                const SizedBox(height: 6),
                Text(product.name, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 7),
                Text(product.description, style: TextStyle(color: colors.onSurfaceVariant, height: 1.4)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(17),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(colors: [Color(0xFFE8F5D8), Color(0xFFD8EFD6)]),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(color: Colors.white.withAlpha(190), borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.local_offer_rounded, color: Color(0xFF286C48)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Лучшая цена сейчас', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 2),
                            Text(NumberFormat.decimalPattern('ru').format(product.bestPrice) + ' ' + currency, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: Color(0xFF145C42))),
                          ],
                        ),
                      ),
                      const Icon(Icons.savings_outlined, color: Color(0xFF286C48), size: 27),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                Text('Сравнение магазинов', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 11),
                for (final offer in product.offers)
                  Builder(
                    builder: (context) {
                      final matchedStores = storeList.where((store) => store.id == offer.storeId).toList();
                      final store = matchedStores.isEmpty ? null : matchedStores.first;
                      final best = offer.price == product.bestPrice;
                      final accent = best ? colors.primary : colors.outline;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 9),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
                          decoration: BoxDecoration(
                            color: best ? colors.primary.withAlpha(18) : colors.surface,
                            borderRadius: BorderRadius.circular(19),
                            border: Border.all(color: best ? colors.primary.withAlpha(95) : colors.outline.withAlpha(55)),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(color: best ? colors.primary.withAlpha(30) : colors.surfaceContainerHighest, borderRadius: BorderRadius.circular(14)),
                                child: Icon(Icons.store_mall_directory_outlined, color: accent),
                              ),
                              const SizedBox(width: 11),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(store?.name ?? offer.storeId, style: const TextStyle(fontWeight: FontWeight.w700)),
                                    if (best) Text('Самое выгодное предложение', style: TextStyle(color: colors.primary, fontSize: 11)),
                                  ],
                                ),
                              ),
                              Text(NumberFormat.decimalPattern('ru').format(offer.price) + ' ' + currency, style: TextStyle(fontWeight: FontWeight.w800, color: best ? colors.primary : colors.onSurface)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                const SizedBox(height: 14),
                Text('Как менялась цена', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text('История по самому выгодному предложению', style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12)),
                const SizedBox(height: 10),
                Container(
                  height: 205,
                  padding: const EdgeInsets.fromLTRB(8, 18, 18, 8),
                  decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(22)),
                  child: _PriceChart(product: product),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () => ref.read(shoppingProvider.notifier).toggle(product.id),
                        icon: Icon(shopping.containsKey(product.id) ? Icons.check_rounded : Icons.add_shopping_cart_rounded),
                        label: Text(shopping.containsKey(product.id) ? 'В списке' : 'В список'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filledTonal(
                      onPressed: () => ref.read(favoritesProvider.notifier).toggle(product.id),
                      icon: Icon(favorites.contains(product.id) ? Icons.favorite_rounded : Icons.favorite_border_rounded),
                      tooltip: 'Избранное',
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PriceChart extends StatelessWidget {
  final Product product;

  const _PriceChart({required this.product});

  @override
  Widget build(BuildContext context) {
    final points = product.bestOffer.history;
    if (points.isEmpty) return const Center(child: Text('Истории цены пока нет'));
    final colors = Theme.of(context).colorScheme;
    final spots = [for (var index = 0; index < points.length; index++) FlSpot(index.toDouble(), points[index].price.toDouble())];
    final minimum = points.map((point) => point.price).reduce((a, b) => a < b ? a : b).toDouble();
    final maximum = points.map((point) => point.price).reduce((a, b) => a > b ? a : b).toDouble();
    final padding = (maximum - minimum).abs() * 0.25 + 1;

    return LineChart(
      LineChartData(
        minY: minimum - padding,
        maxY: maximum + padding,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            barWidth: 3,
            color: colors.primary,
            belowBarData: BarAreaData(show: true, color: colors.primary.withAlpha(25)),
            dotData: const FlDotData(show: false),
          ),
        ],
        titlesData: const FlTitlesData(show: false),
        gridData: FlGridData(show: true, drawVerticalLine: false, getDrawingHorizontalLine: (_) => FlLine(color: colors.outline.withAlpha(45), strokeWidth: 1)),
        borderData: FlBorderData(show: false),
      ),
    );
  }
}