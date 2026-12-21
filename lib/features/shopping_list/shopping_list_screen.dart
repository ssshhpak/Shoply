import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shoply/core/providers/app_providers.dart';
import 'package:shoply/core/router/app_router.dart';
import 'package:shoply/shared/widgets/product_card.dart';

class ShoppingListScreen extends ConsumerWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quantities = ref.watch(shoppingProvider);
    final productsAsync = ref.watch(productsProvider);
    final storesAsync = ref.watch(storesProvider);
    final currency = ref.watch(currencyProvider);
    final colors = Theme.of(context).colorScheme;
    final formatter = NumberFormat.decimalPattern('ru');

    return AppShell(
      index: 3,
      child: SafeArea(
        child: productsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Ошибка: $error')),
          data: (products) => storesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('Ошибка магазинов: $error')),
            data: (stores) {
              final selected = products.where((product) => quantities.containsKey(product.id)).toList();
              if (selected.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(color: const Color(0xFFE4F3D5), borderRadius: BorderRadius.circular(28)),
                          child: const Icon(Icons.shopping_basket_outlined, size: 42, color: Color(0xFF28734D)),
                        ),
                        const SizedBox(height: 18),
                        Text('Список пока пуст', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 7),
                        Text('Добавляй товары, чтобы сравнить общий чек.', textAlign: TextAlign.center, style: TextStyle(color: colors.onSurfaceVariant)),
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () => context.go('/catalog'),
                          icon: const Icon(Icons.storefront_outlined),
                          label: const Text('Открыть каталог'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final totals = <String, int>{};
              for (final store in stores) {
                var total = 0;
                var complete = true;
                for (final product in selected) {
                  final matches = product.offers.where((offer) => offer.storeId == store.id).toList();
                  if (matches.isEmpty) {
                    complete = false;
                    break;
                  }
                  total += matches.first.price * (quantities[product.id] ?? 1);
                }
                if (complete) totals[store.id] = total;
              }
              final sorted = totals.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
              final best = sorted.isEmpty ? null : sorted.first;
              final bestStore = best == null ? null : stores.where((store) => store.id == best.key).first;
              final itemCount = quantities.values.fold<int>(0, (sum, quantity) => sum + quantity);

              return ListView(
                padding: const EdgeInsets.fromLTRB(17, 15, 17, 28),
                children: [
                  Row(
                    children: [
                      Expanded(child: Text('Список покупок', style: Theme.of(context).textTheme.headlineMedium)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(14)),
                        child: Text(itemCount.toString() + ' шт.', style: TextStyle(color: colors.primary, fontWeight: FontWeight.w800, fontSize: 12)),
                      ),
                      IconButton.filledTonal(
                        tooltip: 'Очистить список покупок',
                        onPressed: () async {
                          await ref.read(shoppingProvider.notifier).clear();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Список покупок очищен')));
                          }
                        },
                        icon: const Icon(Icons.delete_sweep_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text('Собери корзину и узнай, где дешевле весь набор.', style: TextStyle(color: colors.onSurfaceVariant)),
                  const SizedBox(height: 16),
                  for (final product in selected)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(21)),
                        child: Row(
                          children: [
                            ProductImage(imageUrl: product.imageUrl, width: 72, height: 76, borderRadius: BorderRadius.circular(15)),
                            const SizedBox(width: 11),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.2)),
                                  const SizedBox(height: 5),
                                  Text(formatter.format(product.bestPrice) + ' ' + currency, style: TextStyle(color: colors.primary, fontSize: 12, fontWeight: FontWeight.w800)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 5),
                            Container(
                              decoration: BoxDecoration(color: colors.surfaceContainerHighest, borderRadius: BorderRadius.circular(15)),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () => ref.read(shoppingProvider.notifier).setQuantity(product.id, (quantities[product.id] ?? 1) - 1),
                                    icon: const Icon(Icons.remove_rounded, size: 18),
                                  ),
                                  Text((quantities[product.id] ?? 1).toString(), style: const TextStyle(fontWeight: FontWeight.w800)),
                                  IconButton(
                                    visualDensity: VisualDensity.compact,
                                    onPressed: () => ref.read(shoppingProvider.notifier).setQuantity(product.id, (quantities[product.id] ?? 1) + 1),
                                    icon: const Icon(Icons.add_rounded, size: 18),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: 10),
                  Text('Где выгоднее?', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  if (best != null)
                    Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(colors: [Color(0xFF155C42), Color(0xFF267A52)]),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(color: Colors.white.withAlpha(35), borderRadius: BorderRadius.circular(14)),
                            child: const Icon(Icons.workspace_premium_outlined, color: Colors.white),
                          ),
                          const SizedBox(width: 11),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(bestStore?.name ?? best.key, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                                const Text('Самый выгодный общий чек', style: TextStyle(color: Colors.white70, fontSize: 11)),
                              ],
                            ),
                          ),
                          Text(formatter.format(best.value) + ' ' + currency, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
                        ],
                      ),
                    ),
                  for (final entry in sorted.skip(best == null ? 0 : 1))
                    Builder(
                      builder: (context) {
                        final store = stores.where((item) => item.id == entry.key).first;
                        final difference = best == null ? 0 : entry.value - best.value;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                            decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(17)),
                            child: Row(
                              children: [
                                Expanded(child: Text(store.name, style: const TextStyle(fontWeight: FontWeight.w700))),
                                Text(
                                  difference == 0 ? formatter.format(entry.value) + ' ' + currency : '+' + formatter.format(difference) + ' ' + currency,
                                  style: TextStyle(color: difference == 0 ? colors.onSurface : colors.onSurfaceVariant, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 13),
                  Text('Цены могут измениться. Уточняй их перед покупкой.', textAlign: TextAlign.center, style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11)),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}