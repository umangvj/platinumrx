part of 'product_bloc.dart';

sealed class ProductState extends Equatable {
  const ProductState();

  @override
  List<Object?> get props => [];
}

class ProductInitial extends ProductState {
  const ProductInitial();
}

class ProductLoading extends ProductState {
  const ProductLoading();
}

class ProductLoaded extends ProductState {
  final List<Product> allProducts;
  final List<Product> displayedProducts;
  final bool isOffline;
  final DateTime? lastSyncAt;
  final String searchQuery;

  const ProductLoaded({
    required this.allProducts,
    required this.displayedProducts,
    this.isOffline = false,
    this.lastSyncAt,
    this.searchQuery = '',
  });

  ProductLoaded copyWith({
    List<Product>? allProducts,
    List<Product>? displayedProducts,
    bool? isOffline,
    DateTime? lastSyncAt,
    String? searchQuery,
  }) {
    return ProductLoaded(
      allProducts: allProducts ?? this.allProducts,
      displayedProducts: displayedProducts ?? this.displayedProducts,
      isOffline: isOffline ?? this.isOffline,
      lastSyncAt: lastSyncAt ?? this.lastSyncAt,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }

  @override
  List<Object?> get props => [
        allProducts,
        displayedProducts,
        isOffline,
        lastSyncAt,
        searchQuery,
      ];
}

class ProductError extends ProductState {
  final String message;
  final bool hasCachedData;

  const ProductError({required this.message, this.hasCachedData = false});

  @override
  List<Object> get props => [message, hasCachedData];
}
