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
    final colors = Theme.of(context).colorScheme;

    return AppShell(
      index: 1,
      child: SafeArea(
        child: products.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Ошибка каталога: $error')),
          data: (all) {
            final categories = ['Все', ...all.map((product) => product.category).toSet()];
            final filtered = category == 'Все' ? all : all.where((product) => product.category == category).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 17, 18, 0),
                  child: Row(
                    children: [
                      Expanded(child: Text('Каталог', style: Theme.of(context).textTheme.headlineMedium)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                        decoration: BoxDecoration(color: colors.surface, borderRadius: BorderRadius.circular(14)),
                        child: Text(all.length.toString() + ' товаров', style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 6, 18, 14),
                  child: Text('Выбирай товар и сравнивай предложения магазинов.', style: TextStyle(color: colors.onSurfaceVariant)),
                ),
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    itemCount: categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 7),
                    itemBuilder: (context, index) {
                      final value = categories.elementAt(index);
                      return ChoiceChip(
                        label: Text(value),
                        selected: category == value,
                        onSelected: (_) => setState(() => category = value),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(child: Text('В этой категории пока нет товаров'))
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(14, 2, 14, 20),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 9),
                          itemBuilder: (context, index) => ProductCard(product: filtered[index], currency: currency),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}