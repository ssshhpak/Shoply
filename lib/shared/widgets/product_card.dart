import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:price_compare/data/models/product.dart';

class ProductImage extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;
  final BorderRadius borderRadius;
  final IconData fallbackIcon;

  const ProductImage({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(18)),
    this.fallbackIcon = Icons.shopping_bag_outlined,
  });

  Widget _fallback(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: const LinearGradient(
            colors: [Color(0xFFE5F2DE), Color(0xFFD3E9D4)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Icon(fallbackIcon, size: height * 0.34, color: const Color(0xFF397759)),
      );

  @override
  Widget build(BuildContext context) {
    Widget image;
    if (imageUrl.startsWith('assets/')) {
      image = Image.asset(
        imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(context),
      );
    } else if (imageUrl.startsWith('http')) {
      image = CachedNetworkImage(
        imageUrl: imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        placeholder: (_, __) => _fallback(context),
        errorWidget: (_, __, ___) => _fallback(context),
      );
    } else {
      image = _fallback(context);
    }
    return ClipRRect(borderRadius: borderRadius, child: image);
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final String currency;
  final bool compact;

  const ProductCard({
    super.key,
    required this.product,
    this.currency = '₸',
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat.decimalPattern('ru');
    final colors = Theme.of(context).colorScheme;

    if (compact) {
      return Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/product/' + product.id),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ProductImage(
                    imageUrl: product.imageUrl,
                    width: double.infinity,
                    height: 132,
                    borderRadius: BorderRadius.zero,
                  ),
                  Positioned(
                    top: 9,
                    left: 9,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.surface.withAlpha(235),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                        child: Text('Лучшая цена', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 11, 12, 13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.2)),
                    const SizedBox(height: 8),
                    Text(
                      'от ' + formatter.format(product.bestPrice) + ' ' + currency,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colors.primary, fontWeight: FontWeight.w800, fontSize: 15),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/product/' + product.id),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ProductImage(imageUrl: product.imageUrl, width: 92, height: 96),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.category.toUpperCase(),
                      style: TextStyle(color: colors.primary, fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                    ),
                    const SizedBox(height: 5),
                    Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.2)),
                    const SizedBox(height: 7),
                    Text(
                      'от ' + formatter.format(product.bestPrice) + ' ' + currency,
                      style: TextStyle(color: colors.primary, fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.arrow_forward_ios_rounded, size: 15, color: colors.outline),
            ],
          ),
        ),
      ),
    );
  }
}