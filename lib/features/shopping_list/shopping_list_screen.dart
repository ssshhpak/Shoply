import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:price_compare/core/providers/app_providers.dart';
import 'package:price_compare/core/router/app_router.dart';

class ShoppingListScreen extends ConsumerWidget {
  const ShoppingListScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quantities = ref.watch(shoppingProvider);
    final productsAsync = ref.watch(productsProvider);
    final storesAsync = ref.watch(storesProvider);
    final currency = ref.watch(currencyProvider);
    final formatter = NumberFormat.decimalPattern('ru');
    return AppShell(index: 3, child: SafeArea(child: productsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Ошибка: $e')),
      data: (products) => storesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Ошибка магазинов: $e')),
        data: (stores) {
          final selected = products.where((p) => quantities.containsKey(p.id)).toList();
          if (selected.isEmpty) return const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.shopping_basket_outlined, size: 64), Text('Список покупок пуст')]));
          final totals = <String,int>{};
          for (final store in stores) {
            var total = 0;
            var complete = true;
            for (final product in selected) {
              final matches = product.offers.where((o) => o.storeId == store.id).toList();
              if (matches.isEmpty) { complete = false; break; }
              total += matches.first.price * (quantities[product.id] ?? 1);
            }
            if (complete) totals[store.id] = total;
          }
          final sorted = totals.entries.toList()..sort((a,b) => a.value.compareTo(b.value));
          final best = sorted.isEmpty ? null : sorted.first;
          final bestStore = best == null ? null : stores.where((s) => s.id == best.key).first;
          return ListView(padding: const EdgeInsets.all(16), children:[
            Text('Список покупок', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            for (final p in selected) Card(child: ListTile(title: Text(p.name), subtitle: Text('Лучшая цена: ${formatter.format(p.bestPrice)} $currency'), trailing: Row(mainAxisSize: MainAxisSize.min, children:[
              IconButton(onPressed: () => ref.read(shoppingProvider.notifier).setQuantity(p.id,(quantities[p.id] ?? 1)-1), icon: const Icon(Icons.remove_circle_outline)),
              Text('${quantities[p.id]}'),
              IconButton(onPressed: () => ref.read(shoppingProvider.notifier).setQuantity(p.id,(quantities[p.id] ?? 1)+1), icon: const Icon(Icons.add_circle_outline)),
            ]))),
            const Divider(),
            Text('Где выгоднее?', style: Theme.of(context).textTheme.titleLarge),
            if (best != null) Card(color: Theme.of(context).colorScheme.primaryContainer, child: ListTile(title: Text(bestStore?.name ?? best.key), subtitle: const Text('Самый выгодный вариант'), trailing: Text('${formatter.format(best.value)} $currency', style: const TextStyle(fontWeight: FontWeight.w800)))),
            for (final entry in sorted.skip(best == null ? 0 : 1)) Builder(builder: (_) {
              final store = stores.where((s) => s.id == entry.key).first;
              final diff = best == null ? 0 : entry.value-best.value;
              return ListTile(title: Text(store.name), trailing: Text(diff == 0 ? '${formatter.format(entry.value)} $currency' : '+${formatter.format(diff)} $currency'));
            }),
          ]);
        },
      ),
    )));
  }
}
