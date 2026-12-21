import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:price_compare/core/providers/app_providers.dart';
import 'package:price_compare/core/router/app_router.dart';
import 'package:price_compare/data/models/product.dart';
import 'package:price_compare/shared/widgets/product_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _search(String value) {
    ref.read(searchHistoryProvider.notifier).add(value);
    context.push('/search?q=' + Uri.encodeComponent(value));
  }

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productsProvider);
    final currency = ref.watch(currencyProvider);
    final colors = Theme.of(context).colorScheme;

    return AppShell(
      index: 0,
      child: SafeArea(
        child: products.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('Не удалось загрузить каталог: $error')),
          data: (items) => ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(color: colors.primary, borderRadius: BorderRadius.circular(16)),
                    child: Icon(Icons.shopping_bag_rounded, color: colors.onPrimary, size: 24),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Shoply', style: Theme.of(context).textTheme.titleLarge),
                        Text('Умные покупки каждый день', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Аккаунт',
                    onPressed: () => context.push('/account'),
                    icon: const Icon(Icons.person_outline_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 23),
              Text('Покупай выгоднее', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text('Сравни цены и выбери лучшее предложение', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
              const SizedBox(height: 15),
              TextField(
                controller: controller,
                onSubmitted: _search,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Что будем искать?',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: IconButton(
                    tooltip: 'Найти',
                    onPressed: () => _search(controller.text),
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _HeroBanner(product: items.isEmpty ? null : items.first, onTap: () => context.push('/catalog')),
              const SizedBox(height: 23),
              _SectionHeading(title: 'Категории', action: 'Весь каталог', onTap: () => context.go('/catalog')),
              const SizedBox(height: 11),
              SizedBox(
                height: 94,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _CategoryTile(title: 'Продукты', icon: Icons.local_grocery_store_rounded, tint: const Color(0xFFE4F3D5), onTap: () => _search('Продукты')),
                    _CategoryTile(title: 'Электроника', icon: Icons.devices_rounded, tint: const Color(0xFFE3EAFE), onTap: () => _search('Электроника')),
                    _CategoryTile(title: 'Одежда', icon: Icons.checkroom_rounded, tint: const Color(0xFFFFE8DE), onTap: () => _search('Одежда')),
                    _CategoryTile(title: 'Для дома', icon: Icons.chair_alt_rounded, tint: const Color(0xFFF4E7FF), onTap: () => _search('Бытовая техника')),
                  ],
                ),
              ),
              const SizedBox(height: 23),
              _SectionHeading(title: 'Популярное', action: 'Смотреть всё', onTap: () => context.go('/catalog')),
              const SizedBox(height: 12),
              SizedBox(
                height: 244,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: items.take(8).length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) => SizedBox(
                    width: 178,
                    child: ProductCard(product: items[index], currency: currency, compact: true),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: colors.outline.withAlpha(60)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: const Color(0xFFE5F3D4), borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.trending_down_rounded, color: Color(0xFF28734D)),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Сравнивай спокойно', style: TextStyle(fontWeight: FontWeight.w800)),
                          SizedBox(height: 3),
                          Text('Цены — снимок каталога, уточняй их в магазине.', style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  final Product? product;
  final VoidCallback onTap;

  const _HeroBanner({required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 176,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFF155C42), Color(0xFF267A52)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(right: -34, top: -62, child: Container(width: 205, height: 205, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x3322A96E)))),
          Positioned(right: 13, top: 17, bottom: 17, width: 116, child: Transform.rotate(angle: 0.055, child: ProductImage(imageUrl: product?.imageUrl ?? '', width: 116, height: 142))),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 138, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                  decoration: BoxDecoration(color: const Color(0x33FFFFFF), borderRadius: BorderRadius.circular(20)),
                  child: const Text('SHOP SMART', style: TextStyle(color: Colors.white, fontSize: 9, letterSpacing: 1.1, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 10),
                const Text('Выгода\nв каждом выборе', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800, height: 1.12)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: onTap,
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Открыть каталог', style: TextStyle(color: Color(0xFFD8F36A), fontSize: 11, fontWeight: FontWeight.w700)),
                      SizedBox(width: 5),
                      Icon(Icons.arrow_forward_rounded, size: 14, color: Color(0xFFD8F36A)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onTap;

  const _SectionHeading({required this.title, required this.action, required this.onTap});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
          TextButton(onPressed: onTap, child: Text(action)),
        ],
      );
}

class _CategoryTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color tint;
  final VoidCallback onTap;

  const _CategoryTile({required this.title, required this.icon, required this.tint, required this.onTap});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 10),
        child: InkWell(
          borderRadius: BorderRadius.circular(19),
          onTap: onTap,
          child: Container(
            width: 102,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(19)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 35,
                  height: 35,
                  decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(12)),
                  child: Icon(icon, size: 19, color: const Color(0xFF265E43)),
                ),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11)),
              ],
            ),
          ),
        ),
      );
}