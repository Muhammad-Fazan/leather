import '../../../../core/bloc/bloc.dart';
import '../../domain/entities/product.dart';
import '../../domain/usecases/get_products.dart';

part 'catalog_event.dart';
part 'catalog_state.dart';

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  CatalogBloc(this._getProducts) : super(const CatalogState()) {
    on<CatalogStarted>(_onStarted);
    on<CatalogCategorySelected>(_onCategorySelected);
  }

  final GetProducts _getProducts;

  Future<void> _onStarted(CatalogStarted event, Emitter<CatalogState> emit) async {
    emit(state.copyWith(status: CatalogStatus.loading));
    try {
      final products = await _getProducts(category: state.selected);
      emit(state.copyWith(status: CatalogStatus.ready, products: products));
    } catch (e) {
      emit(state.copyWith(status: CatalogStatus.failure, message: e.toString()));
    }
  }

  Future<void> _onCategorySelected(
    CatalogCategorySelected event,
    Emitter<CatalogState> emit,
  ) async {
    emit(
      state.copyWith(
        status: CatalogStatus.loading,
        selected: event.category,
        clearSelected: event.category == null,
      ),
    );
    try {
      final products = await _getProducts(category: event.category);
      emit(
        state.copyWith(
          status: CatalogStatus.ready,
          products: products,
          selected: event.category,
          clearSelected: event.category == null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: CatalogStatus.failure, message: e.toString()));
    }
  }
}
