part of 'catalog_bloc.dart';

sealed class CatalogEvent extends Equatable {
  const CatalogEvent();

  @override
  List<Object?> get props => [];
}

final class CatalogStarted extends CatalogEvent {
  const CatalogStarted();
}

final class CatalogCategorySelected extends CatalogEvent {
  const CatalogCategorySelected(this.category);

  final ProductCategory? category;

  @override
  List<Object?> get props => [category];
}
