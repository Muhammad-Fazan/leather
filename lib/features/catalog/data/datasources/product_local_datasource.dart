import '../../../../core/constants/app_assets.dart';
import '../../domain/entities/product.dart';

class ProductLocalDataSource {
  const ProductLocalDataSource();

  List<Product> fetchAll() => _products;

  Product? fetchById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  static const _products = <Product>[
    Product(
      id: 'w1',
      name: 'Heritage Bifold',
      description:
          'Hand-finished cognac leather bifold with precision stitching and a floating silhouette.',
      price: 148,
      category: ProductCategory.wallets,
      imageAsset: AppAssets.wallet02,
      gallery: [AppAssets.wallet01, AppAssets.wallet03, AppAssets.wallet08],
    ),
    Product(
      id: 'w2',
      name: 'Orbit Cardholder',
      description:
          'Slim original leather cardholder — cinematic grain, warm amber edge paint.',
      price: 98,
      category: ProductCategory.wallets,
      imageAsset: AppAssets.wallet01,
      gallery: [AppAssets.wallet07, AppAssets.wallet05],
    ),
    Product(
      id: 'w3',
      name: 'Exploded Atelier',
      description:
          'Architectural leather construction revealed layer by layer — craft you can feel.',
      price: 176,
      category: ProductCategory.wallets,
      imageAsset: AppAssets.wallet06,
      gallery: [AppAssets.wallet10, AppAssets.wallet04],
    ),
    Product(
      id: 'w4',
      name: 'Night Pocket',
      description:
          'Everyday carry wallet in deep espresso leather with soft-touch interior.',
      price: 128,
      category: ProductCategory.wallets,
      imageAsset: AppAssets.wallet12,
      gallery: [AppAssets.wallet09, AppAssets.wallet11],
    ),
    Product(
      id: 'b1',
      name: 'Voyager Brief',
      description:
          'Full-grain leather briefcase with solid brass hardware and padded laptop sleeve.',
      price: 420,
      category: ProductCategory.bags,
      imageAsset: AppAssets.bagCarry,
      gallery: [AppAssets.bagCarry],
    ),
    Product(
      id: 'b2',
      name: 'Crossbody Ember',
      description:
          'Compact crossbody in distressed leather — city-ready and travel-light.',
      price: 265,
      category: ProductCategory.bags,
      imageAsset: AppAssets.bagCarry,
      gallery: [AppAssets.wallet03],
    ),
    Product(
      id: 'j1',
      name: 'Rider Jacket',
      description:
          'Classic rider cut in butter-soft original leather with quilted lining.',
      price: 680,
      category: ProductCategory.jackets,
      imageAsset: AppAssets.jacketRider,
      gallery: [AppAssets.jacketRider],
    ),
    Product(
      id: 'j2',
      name: 'Studio Bomber',
      description:
          'Relaxed bomber silhouette, cognac shell, matte black hardware.',
      price: 540,
      category: ProductCategory.jackets,
      imageAsset: AppAssets.jacketRider,
      gallery: [AppAssets.wallet12],
    ),
  ];
}
