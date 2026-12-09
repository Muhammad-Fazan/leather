part of 'cart_bloc.dart';

final class CartState extends Equatable {
  const CartState({this.items = const []});

  final List<CartItem> items;

  int get totalCount => items.fold(0, (sum, i) => sum + i.quantity);

  double get totalPrice => items.fold(0, (sum, i) => sum + i.lineTotal);

  CartState copyWith({List<CartItem>? items}) => CartState(items: items ?? this.items);

  @override
  List<Object?> get props => [items];
}
