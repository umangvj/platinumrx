part of 'cart_bloc.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object> get props => [];
}

class CartLoadRequested extends CartEvent {
  const CartLoadRequested();
}

class CartItemAdded extends CartEvent {
  final CartItem item;
  const CartItemAdded(this.item);

  @override
  List<Object> get props => [item];
}

class CartItemQuantityChanged extends CartEvent {
  final int productId;
  final int quantity;
  const CartItemQuantityChanged({required this.productId, required this.quantity});

  @override
  List<Object> get props => [productId, quantity];
}

class CartItemRemoved extends CartEvent {
  final int productId;
  const CartItemRemoved(this.productId);

  @override
  List<Object> get props => [productId];
}

class CartCleared extends CartEvent {
  const CartCleared();
}
