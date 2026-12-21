import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shoply/data/datasources/local_store.dart';
import 'package:shoply/data/models/product.dart';
import 'package:shoply/data/models/store.dart';
import 'package:shoply/data/repositories/product_repository.dart';
import 'package:shoply/data/repositories/product_repository_impl.dart';

final repositoryProvider = Provider<ProductRepository>((ref) => ProductRepositoryImpl(bundle: rootBundle));

final productsProvider = FutureProvider<List<Product>>((ref) => ref.watch(repositoryProvider).getProducts());
final storesProvider = FutureProvider<List<Store>>((ref) => ref.watch(repositoryProvider).getStores());

final favoritesProvider = StateNotifierProvider<FavoritesNotifier, Set<String>>((ref) => FavoritesNotifier());
class FavoritesNotifier extends StateNotifier<Set<String>> {
  FavoritesNotifier() : super(Hive.box<String>(LocalStore.favorites).values.toSet());
  void toggle(String id) {
    final box = Hive.box<String>(LocalStore.favorites);
    if (state.contains(id)) {
      box.delete(id);
      state = {...state}..remove(id);
    } else {
      box.put(id, id);
      state = {...state, id};
    }
  }

  Future<void> clear() async {
    await Hive.box<String>(LocalStore.favorites).clear();
    state = <String>{};
  }
}

final shoppingProvider = StateNotifierProvider<ShoppingNotifier, Map<String, int>>((ref) => ShoppingNotifier());
class ShoppingNotifier extends StateNotifier<Map<String, int>> {
  ShoppingNotifier() : super(Map<String, int>.fromEntries(Hive.box<String>(LocalStore.shopping).keys.map((key) => MapEntry(key.toString(), int.parse(Hive.box<String>(LocalStore.shopping).get(key.toString()) ?? '1')))));
  void setQuantity(String id, int quantity) {
    final box = Hive.box<String>(LocalStore.shopping);
    if (quantity <= 0) {
      box.delete(id);
      final next = {...state}..remove(id);
      state = next;
    } else {
      box.put(id, quantity.toString());
      state = {...state, id: quantity};
    }
  }
  void toggle(String id) => setQuantity(id, state.containsKey(id) ? 0 : 1);
  void remove(String id) => setQuantity(id, 0);

  Future<void> clear() async {
    await Hive.box<String>(LocalStore.shopping).clear();
    state = <String, int>{};
  }
}

final searchHistoryProvider = StateNotifierProvider<SearchHistoryNotifier, List<String>>((ref) => SearchHistoryNotifier());
class SearchHistoryNotifier extends StateNotifier<List<String>> {
  SearchHistoryNotifier() : super(Hive.box<String>(LocalStore.history).values.toList().reversed.toList());
  void add(String value) {
    if (value.trim().isEmpty) return;
    final box = Hive.box<String>(LocalStore.history);
    final existing = box.values.toList();
    for (final key in box.keys.where((k) => box.get(k) == value).toList()) {
      box.delete(key);
    }
    box.add(value);
    state = [value, ...existing.where((e) => e != value)].take(8).toList();
  }
  Future<void> clear() async {
    await Hive.box<String>(LocalStore.history).clear();
    state = [];
  }
}

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, ThemeMode>((ref) => ThemeModeNotifier());
class ThemeModeNotifier extends StateNotifier<ThemeMode> {
  ThemeModeNotifier() : super(_read()) {
    state = _read();
  }
  static ThemeMode _read() {
    final value = Hive.box(LocalStore.settings).get('theme', defaultValue: 'system') as String;
    return value == 'light' ? ThemeMode.light : value == 'dark' ? ThemeMode.dark : ThemeMode.system;
  }
  void set(ThemeMode mode) {
    Hive.box(LocalStore.settings).put('theme', mode.name);
    state = mode;
  }
}

final currencyProvider = StateNotifierProvider<CurrencyNotifier, String>((ref) => CurrencyNotifier());
class CurrencyNotifier extends StateNotifier<String> {
  CurrencyNotifier() : super(Hive.box(LocalStore.settings).get('currency', defaultValue: '₸') as String);
  void set(String value) {
    Hive.box(LocalStore.settings).put('currency', value);
    state = value;
  }
}
