import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:price_compare/data/models/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final String currency;
  const ProductCard({super.key, required this.product, this.currency = '₸'});

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.decimalPattern('ru');
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/product/${product.id}'),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: CachedNetworkImage(imageUrl: product.imageUrl, width: 82, height: 82, fit: BoxFit.cover, placeholder: (_, __) => Container(color: Colors.grey.shade300), errorWidget: (_, __, ___) => const Icon(Icons.image_not_supported)),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Text(product.category, style: TextStyle(color: Theme.of(context).colorScheme.outline)),
              const SizedBox(height: 8),
              Text('от ${formatter.format(product.bestPrice)} $currency', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800)),
            ])),
            const Icon(Icons.chevron_right),
          ]),
        ),
      ),
    );
  }
}
