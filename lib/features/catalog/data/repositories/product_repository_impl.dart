import '../../domain/entities/product.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_local_datasource.dart';

class ProductRepositoryImpl implements ProductRepository {
  const ProductRepositoryImpl(this._local);

  final ProductLocalDataSource _local;

  @override
  Future<List<Product>> getProducts({ProductCategory? category}) async {
    await Future<void>.delayed(const Duration(milliseconds: 120));
    final all = _local.fetchAll();
    if (category == null) return all;
    return all.where((p) => p.category == category).toList();
  }

  @override
  Future<Product?> getProductById(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    return _local.fetchById(id);
  }
}
