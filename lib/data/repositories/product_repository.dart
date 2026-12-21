import '../models/product.dart';
import '../models/store.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts();
  Future<List<Store>> getStores();
  Future<Product?> getProductById(String id);
  Future<List<Product>> search(String query);
}
