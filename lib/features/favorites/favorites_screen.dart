import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shoply/core/providers/app_providers.dart';
import 'package:shoply/core/router/app_router.dart';
import 'package:shoply/shared/widgets/product_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ids = ref.watch(favoritesProvider);
    final products = ref.watch(productsProvider);
    final currency = ref.watch(currencyProvider);
    final colors = Theme.of(context).colorScheme;

    return AppShell(
      index: 2,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 15, 13, 12),
              child: Row(
                children: [
                  Expanded(child: Text('Избранное', style: Theme.of(context).textTheme.headlineMedium)),
                  if (ids.isNotEmpty)
                    Text(ids.length.toString(), style: TextStyle(color: colors.onSurfaceVariant, fontWeight: FontWeight.w700)),
                  const SizedBox(width: 6),
                  IconButton.filledTonal(
                    tooltip: 'Очистить избранное',
                    onPressed: ids.isEmpty
                        ? null
                        : () async {
                            await ref.read(favoritesProvider.notifier).clear();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Избранное очищено')));
                            }
                          },
                    icon: const Icon(Icons.delete_sweep_outlined),
                  ),
                ],
              ),
            ),
            Expanded(
              child: products.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('Ошибка: $error')),
                data: (all) {
                  final saved = all.where((product) => ids.contains(product.id)).toList();
                  if (saved.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(25)),
                            child: Icon(Icons.favorite_border_rounded, size: 38, color: colors.primary),
                          ),
                          const SizedBox(height: 12),
                          Text('Избранное пока пусто', style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text('Сохраняй товары, которые понравились.', style: TextStyle(color: colors.onSurfaceVariant)),
                        ],
                      ),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 20),
                    itemCount: saved.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 9),
                    itemBuilder: (context, index) {
                      final product = saved[index];
                      return Stack(
                        children: [
                          ProductCard(product: product, currency: currency),
                          if (product.hasRecentDrop)
                            const Positioned(right: 7, top: 7, child: Chip(label: Text('Цена упала'))),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}