import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:platinumrx/features/cart/domain/entities/cart_item.dart';
import 'package:platinumrx/features/cart/domain/usecases/add_to_cart.dart';
import 'package:platinumrx/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:platinumrx/features/cart/domain/usecases/update_cart_item.dart';
import 'package:platinumrx/features/cart/domain/repositories/cart_repository.dart';

part 'cart_event.dart';
part 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository cartRepository;
  final AddToCart addToCart;
  final UpdateCartItem updateCartItem;
  final RemoveFromCart removeFromCart;

  CartBloc({
    required this.cartRepository,
    required this.addToCart,
    required this.updateCartItem,
    required this.removeFromCart,
  }) : super(const CartInitial()) {
    on<CartLoadRequested>(_onLoadRequested);
    on<CartItemAdded>(_onItemAdded);
    on<CartItemQuantityChanged>(_onQuantityChanged);
    on<CartItemRemoved>(_onItemRemoved);
    on<CartCleared>(_onCartCleared);
  }

  Future<void> _onLoadRequested(
    CartLoadRequested event,
    Emitter<CartState> emit,
  ) async {
    emit(const CartLoading());
    final result = await cartRepository.getCartItems();
    result.fold(
      (failure) => emit(CartError(failure.message)),
      (items) => emit(CartLoaded.fromItems(items)),
    );
  }

  Future<void> _onItemAdded(
    CartItemAdded event,
    Emitter<CartState> emit,
  ) async {
    final current = _currentItems();
    final existing = current.where((i) => i.productId == event.item.productId);
    final CartItem itemToSave;

    if (existing.isNotEmpty) {
      itemToSave = existing.first.copyWith(
        quantity: existing.first.quantity + event.item.quantity,
      );
    } else {
      itemToSave = event.item;
    }

    final result = await addToCart(itemToSave);
    result.fold(
      (failure) => emit(CartError(failure.message)),
      (_) {
        final updated = [
          for (final i in current)
            if (i.productId == itemToSave.productId) itemToSave else i,
          if (existing.isEmpty) itemToSave,
        ];
        emit(CartLoaded.fromItems(updated));
      },
    );
  }

  Future<void> _onQuantityChanged(
    CartItemQuantityChanged event,
    Emitter<CartState> emit,
  ) async {
    if (event.quantity <= 0) {
      add(CartItemRemoved(event.productId));
      return;
    }

    final current = _currentItems();
    final existing = current.where((i) => i.productId == event.productId);
    if (existing.isEmpty) return;

    final updated = existing.first.copyWith(quantity: event.quantity);
    final result = await updateCartItem(updated);
    result.fold(
      (failure) => emit(CartError(failure.message)),
      (_) {
        final newList = current
            .map((i) => i.productId == event.productId ? updated : i)
            .toList();
        emit(CartLoaded.fromItems(newList));
      },
    );
  }

  Future<void> _onItemRemoved(
    CartItemRemoved event,
    Emitter<CartState> emit,
  ) async {
    final result = await removeFromCart(event.productId);
    result.fold(
      (failure) => emit(CartError(failure.message)),
      (_) {
        final updated =
            _currentItems().where((i) => i.productId != event.productId).toList();
        emit(CartLoaded.fromItems(updated));
      },
    );
  }

  Future<void> _onCartCleared(
    CartCleared event,
    Emitter<CartState> emit,
  ) async {
    final result = await cartRepository.clearCart();
    result.fold(
      (failure) => emit(CartError(failure.message)),
      (_) => emit(CartLoaded.fromItems([])),
    );
  }

  List<CartItem> _currentItems() {
    if (state is CartLoaded) return (state as CartLoaded).items;
    return [];
  }
}
