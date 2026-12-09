import '../entities/product.dart';

abstract class ProductRepository {
  Future<List<Product>> getProducts({ProductCategory? category});
  Future<Product?> getProductById(String id);
}
