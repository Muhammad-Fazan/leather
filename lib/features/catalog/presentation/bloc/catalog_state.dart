part of 'catalog_bloc.dart';

enum CatalogStatus { initial, loading, ready, failure }

final class CatalogState extends Equatable {
  const CatalogState({
    this.status = CatalogStatus.initial,
    this.products = const [],
    this.selected,
    this.message,
  });

  final CatalogStatus status;
  final List<Product> products;
  final ProductCategory? selected;
  final String? message;

  CatalogState copyWith({
    CatalogStatus? status,
    List<Product>? products,
    ProductCategory? selected,
    bool clearSelected = false,
    String? message,
  }) {
    return CatalogState(
      status: status ?? this.status,
      products: products ?? this.products,
      selected: clearSelected ? null : (selected ?? this.selected),
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, products, selected, message];
}
