import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:price_compare/core/providers/app_providers.dart';
import 'package:price_compare/core/router/app_router.dart';
import 'package:price_compare/shared/widgets/product_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final controller = TextEditingController();
  @override
  void dispose() { controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    final currency = ref.watch(currencyProvider);
    return AppShell(index: 0, child: SafeArea(child: products.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Ошибка загрузки: $e')),
      data: (items) => ListView(padding: const EdgeInsets.all(16), children: [
        Text('PriceCompare', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('Сравните цены перед покупкой'),
        const SizedBox(height: 16),
        TextField(controller: controller, onSubmitted: (v) { ref.read(searchHistoryProvider.notifier).add(v); context.push('/search?q=${Uri.encodeComponent(v)}'); }, decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: 'Поиск товара', suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: () { ref.read(searchHistoryProvider.notifier).add(controller.text); context.push('/search?q=${Uri.encodeComponent(controller.text)}'); }), filled: true)),
        const SizedBox(height: 18),
        Text('Категории', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: const [
          _CategoryChip('Продукты', Icons.shopping_basket),
          _CategoryChip('Электроника', Icons.phone_android),
          _CategoryChip('Одежда', Icons.checkroom),
          _CategoryChip('Бытовая техника', Icons.kitchen),
        ]),
        const SizedBox(height: 18),
        Text('Популярные товары', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        for (final product in items.take(8)) ProductCard(product: product, currency: currency),
      ]),
    )));
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  const _CategoryChip(this.label, this.icon);
  @override
  Widget build(BuildContext context) => ActionChip(label: Text(label), avatar: Icon(icon, size: 18), onPressed: () => context.push('/search?q=${Uri.encodeComponent(label)}'));
}
