part of 'cart_bloc.dart';

sealed class CartState extends Equatable {
  const CartState();

  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState {
  const CartInitial();
}

class CartLoading extends CartState {
  const CartLoading();
}

class CartLoaded extends CartState {
  final List<CartItem> items;
  final double totalPrice;
  final int totalItems;

  const CartLoaded({
    required this.items,
    required this.totalPrice,
    required this.totalItems,
  });

  factory CartLoaded.fromItems(List<CartItem> items) {
    return CartLoaded(
      items: items,
      totalPrice: items.fold(0.0, (sum, i) => sum + i.price * i.quantity),
      totalItems: items.fold(0, (sum, i) => sum + i.quantity),
    );
  }

  @override
  List<Object?> get props => [items, totalPrice, totalItems];
}

class CartError extends CartState {
  final String message;
  const CartError(this.message);

  @override
  List<Object> get props => [message];
}
