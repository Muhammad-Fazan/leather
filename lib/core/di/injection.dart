import '../../features/catalog/data/datasources/product_local_datasource.dart';
import '../../features/catalog/data/repositories/product_repository_impl.dart';
import '../../features/catalog/domain/repositories/product_repository.dart';
import '../../features/catalog/domain/usecases/get_product_by_id.dart';
import '../../features/catalog/domain/usecases/get_products.dart';

/// Lightweight manual DI — swap for get_it later if needed.
class Injection {
  Injection._();

  static final ProductLocalDataSource productLocal = const ProductLocalDataSource();

  static final ProductRepository productRepository =
      ProductRepositoryImpl(productLocal);

  static final GetProducts getProducts = GetProducts(productRepository);

  static final GetProductById getProductById = GetProductById(productRepository);
}
