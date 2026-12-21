import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/product.dart';
import '../models/store.dart';
import 'product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final AssetBundle bundle;
  List<Product>? _products;
  List<Store>? _stores;

  ProductRepositoryImpl({required this.bundle});

  @override
  Future<List<Product>> getProducts() async {
    if (_products != null) return _products!;
    final raw = await bundle.loadString('assets/data/products.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _products = list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
    return _products!;
  }

  @override
  Future<List<Store>> getStores() async {
    if (_stores != null) return _stores!;
    final raw = await bundle.loadString('assets/data/stores.json');
    final list = jsonDecode(raw) as List<dynamic>;
    _stores = list.map((e) => Store.fromJson(e as Map<String, dynamic>)).toList();
    return _stores!;
  }

  @override
  Future<Product?> getProductById(String id) async {
    final products = await getProducts();
    for (final product in products) {
      if (product.id == id) return product;
    }
    return null;
  }

  @override
  Future<List<Product>> search(String query) async {
    final normalized = query.trim().toLowerCase();
    final products = await getProducts();
    if (normalized.isEmpty) return products;
    return products.where((p) => p.name.toLowerCase().contains(normalized) || p.category.toLowerCase().contains(normalized)).toList();
  }
}
