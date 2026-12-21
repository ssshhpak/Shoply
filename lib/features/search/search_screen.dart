import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:price_compare/core/providers/app_providers.dart';
import 'package:price_compare/shared/widgets/product_card.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final String? initialQuery;
  const SearchScreen({super.key, this.initialQuery});
  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController controller;
  Timer? debounce;
  String query = '';
  String category = 'Все';
  String sort = 'Цена';
  int maxPrice = 500000;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: widget.initialQuery);
    query = widget.initialQuery ?? '';
  }
  @override
  void dispose() { debounce?.cancel(); controller.dispose(); super.dispose(); }

  void updateQuery(String value) {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() => query = value);
      if (value.trim().isNotEmpty) ref.read(searchHistoryProvider.notifier).add(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final currency = ref.watch(currencyProvider);
    final productsAsync = ref.watch(productsProvider);
    return Scaffold(appBar: AppBar(title: const Text('Результаты')), body: productsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Ошибка загрузки: $e')),
      data: (all) {
        var result = all.where((p) => p.name.toLowerCase().contains(query.toLowerCase()) || p.category.toLowerCase().contains(query.toLowerCase())).where((p) => category == 'Все' || p.category == category).where((p) => p.bestPrice <= maxPrice).toList();
        if (sort == 'Цена') result.sort((a,b) => a.bestPrice.compareTo(b.bestPrice));
        if (sort == 'Название') result.sort((a,b) => a.name.compareTo(b.name));
        return Column(children: [
          Padding(padding: const EdgeInsets.all(12), child: TextField(controller: controller, onChanged: updateQuery, decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Поиск'))),
          SingleChildScrollView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), child: Row(children: [
            for (final value in ['Все','Продукты','Электроника','Одежда','Бытовая техника']) Padding(padding: const EdgeInsets.only(right: 6), child: ChoiceChip(label: Text(value), selected: category == value, onSelected: (_) => setState(() => category = value))),
            ChoiceChip(label: Text(sort), selected: true, onSelected: (_) => setState(() => sort = sort == 'Цена' ? 'Название' : 'Цена')),
          ])),
          Expanded(child: result.isEmpty ? const Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.search_off, size: 64), SizedBox(height: 8), Text('Ничего не найдено')])) : ListView(padding: const EdgeInsets.all(12), children: [for (final p in result) ProductCard(product: p, currency: currency)])),
        ]);
      },
    ));
  }
}
