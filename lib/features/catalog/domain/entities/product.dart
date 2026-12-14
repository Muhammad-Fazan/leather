import '../../../../core/bloc/equatable.dart';

enum ProductCategory { wallets, bags, jackets }

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.imageAsset,
    this.gallery = const [],
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final ProductCategory category;
  final String imageAsset;
  final List<String> gallery;

  String get priceLabel => '\$${price.toStringAsFixed(0)}';

  @override
  List<Object?> get props => [id, name, price, category, imageAsset];
}
