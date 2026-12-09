import '../../../../core/bloc/bloc.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../domain/entities/cart_item.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<CartItemAdded>(_onAdded);
    on<CartItemRemoved>(_onRemoved);
    on<CartQuantityChanged>(_onQuantityChanged);
    on<CartCleared>(_onCleared);
  }

  void _onAdded(CartItemAdded event, Emitter<CartState> emit) {
    final items = [...state.items];
    final index = items.indexWhere((i) => i.product.id == event.product.id);
    if (index >= 0) {
      items[index] = items[index].copyWith(quantity: items[index].quantity + 1);
    } else {
      items.add(CartItem(product: event.product));
    }
    emit(state.copyWith(items: items));
  }

  void _onRemoved(CartItemRemoved event, Emitter<CartState> emit) {
    emit(state.copyWith(
      items: state.items.where((i) => i.product.id != event.productId).toList(),
    ));
  }

  void _onQuantityChanged(CartQuantityChanged event, Emitter<CartState> emit) {
    if (event.quantity <= 0) {
      add(CartItemRemoved(event.productId));
      return;
    }
    emit(state.copyWith(
      items: state.items
          .map(
            (i) => i.product.id == event.productId
                ? i.copyWith(quantity: event.quantity)
                : i,
          )
          .toList(),
    ));
  }

  void _onCleared(CartCleared event, Emitter<CartState> emit) {
    emit(const CartState());
  }
}
