import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:platinumrx/core/network/network_info.dart';
import 'package:platinumrx/features/products/domain/entities/product.dart';
import 'package:platinumrx/features/products/domain/usecases/get_last_sync_time.dart';
import 'package:platinumrx/features/products/domain/usecases/get_products.dart';
import 'package:platinumrx/features/products/domain/usecases/search_products.dart';

part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final GetProducts getProducts;
  final SearchProducts searchProducts;
  final NetworkInfo networkInfo;
  final GetLastSyncTime getLastSyncTime;

  ProductBloc({
    required this.getProducts,
    required this.searchProducts,
    required this.networkInfo,
    required this.getLastSyncTime,
  }) : super(const ProductInitial()) {
    on<ProductLoadRequested>(_onLoadRequested);
    on<ProductRefreshRequested>(_onRefreshRequested);
    on<ProductSearchChanged>(_onSearchChanged);
  }

  Future<void> _onLoadRequested(
    ProductLoadRequested event,
    Emitter<ProductState> emit,
  ) async {
    emit(const ProductLoading());
    await _fetchAndEmit(emit);
  }

  Future<void> _onRefreshRequested(
    ProductRefreshRequested event,
    Emitter<ProductState> emit,
  ) async {
    if (state is ProductLoaded) {
      // Keep current data visible while refreshing
      emit((state as ProductLoaded).copyWith(isOffline: false));
    } else {
      emit(const ProductLoading());
    }
    await _fetchAndEmit(emit, forceRefresh: true);
  }

  void _onSearchChanged(
    ProductSearchChanged event,
    Emitter<ProductState> emit,
  ) {
    if (state is! ProductLoaded) return;
    final current = state as ProductLoaded;

    final query = event.query.trim().toLowerCase();

    if (query.isEmpty) {
      emit(current.copyWith(
        displayedProducts: current.allProducts,
        searchQuery: '',
      ));
      return;
    }

    final filtered = current.allProducts
        .where((p) => p.title.toLowerCase().contains(query))
        .toList();

    emit(current.copyWith(
      displayedProducts: filtered,
      searchQuery: event.query,
    ));
  }

  Future<void> _fetchAndEmit(
    Emitter<ProductState> emit, {
    bool forceRefresh = false,
  }) async {
    final isOnline = await networkInfo.isConnected;
    final result = await getProducts(forceRefresh: forceRefresh);
    await result.fold(
      (failure) async => emit(ProductError(message: failure.message)),
      (products) async {
        DateTime? lastSyncAt;
        if (!isOnline) {
          final syncResult = await getLastSyncTime();
          syncResult.fold((_) {}, (time) => lastSyncAt = time);
        }
        emit(ProductLoaded(
          allProducts: products,
          displayedProducts: products,
          isOffline: !isOnline,
          lastSyncAt: lastSyncAt,
        ));
      },
    );
  }
}
