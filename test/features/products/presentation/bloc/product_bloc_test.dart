import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platinumrx/core/errors/failures.dart';
import 'package:platinumrx/core/network/network_info.dart';
import 'package:platinumrx/features/products/domain/entities/product.dart';
import 'package:platinumrx/features/products/domain/usecases/get_last_sync_time.dart';
import 'package:platinumrx/features/products/domain/usecases/get_products.dart';
import 'package:platinumrx/features/products/domain/usecases/search_products.dart';
import 'package:platinumrx/features/products/presentation/bloc/product_bloc.dart';

class MockGetProducts extends Mock implements GetProducts {}

class MockSearchProducts extends Mock implements SearchProducts {}

class MockGetLastSyncTime extends Mock implements GetLastSyncTime {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

const _tProduct = Product(
  id: 1,
  title: 'Fjallraven Backpack',
  price: 109.95,
  description: 'Your perfect pack',
  category: 'men clothing',
  imageUrl: 'https://example.com/backpack.jpg',
  ratingRate: 3.9,
  ratingCount: 120,
);

const _tProduct2 = Product(
  id: 2,
  title: 'Casual Cotton T-Shirt',
  price: 22.3,
  description: 'Slim-fitting style',
  category: 'men clothing',
  imageUrl: 'https://example.com/tshirt.jpg',
  ratingRate: 4.1,
  ratingCount: 259,
);

final _tProducts = [_tProduct, _tProduct2];

void main() {
  late MockGetProducts mockGetProducts;
  late MockSearchProducts mockSearchProducts;
  late MockGetLastSyncTime mockGetLastSyncTime;
  late MockNetworkInfo mockNetworkInfo;

  setUp(() {
    mockGetProducts = MockGetProducts();
    mockSearchProducts = MockSearchProducts();
    mockGetLastSyncTime = MockGetLastSyncTime();
    mockNetworkInfo = MockNetworkInfo();
  });

  ProductBloc buildBloc() => ProductBloc(
        getProducts: mockGetProducts,
        searchProducts: mockSearchProducts,
        networkInfo: mockNetworkInfo,
        getLastSyncTime: mockGetLastSyncTime,
      );

  // ─── ProductLoadRequested ─────────────────────────────────────────────────

  group('ProductLoadRequested', () {
    test('emits [ProductLoading, ProductLoaded] on successful fetch when online',
        () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockGetProducts(forceRefresh: any(named: 'forceRefresh')))
          .thenAnswer((_) async => Right(_tProducts));

      final bloc = buildBloc();
      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const ProductLoading(),
          ProductLoaded(
            allProducts: _tProducts,
            displayedProducts: _tProducts,
            isOffline: false,
          ),
        ]),
      );

      bloc.add(const ProductLoadRequested());
      await expectation;
      await bloc.close();
    });

    test('emits [ProductLoading, ProductError] when getProducts fails',
        () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockGetProducts(forceRefresh: any(named: 'forceRefresh')))
          .thenAnswer(
              (_) async => const Left(ServerFailure('Server error')));

      final bloc = buildBloc();
      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const ProductLoading(),
          const ProductError(message: 'Server error'),
        ]),
      );

      bloc.add(const ProductLoadRequested());
      await expectation;
      await bloc.close();
    });

    test('emits ProductLoaded with isOffline=true and lastSyncAt when offline',
        () async {
      final tSyncTime = DateTime(2025, 6, 15, 10, 30);
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => false);
      when(() => mockGetProducts(forceRefresh: any(named: 'forceRefresh')))
          .thenAnswer((_) async => Right(_tProducts));
      when(() => mockGetLastSyncTime())
          .thenAnswer((_) async => Right(tSyncTime));

      final bloc = buildBloc();
      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const ProductLoading(),
          predicate<ProductState>(
            (s) =>
                s is ProductLoaded &&
                s.isOffline == true &&
                s.allProducts == _tProducts &&
                s.lastSyncAt == tSyncTime,
            'ProductLoaded with isOffline=true',
          ),
        ]),
      );

      bloc.add(const ProductLoadRequested());
      await expectation;
      await bloc.close();
    });
  });

  // ─── ProductRefreshRequested ──────────────────────────────────────────────

  group('ProductRefreshRequested', () {
    test(
        'keeps existing data visible then emits updated ProductLoaded on refresh',
        () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockGetProducts(forceRefresh: any(named: 'forceRefresh')))
          .thenAnswer((_) async => Right(_tProducts));

      final bloc = buildBloc();
      // ignore: invalid_use_of_visible_for_testing_member
      bloc.emit(ProductLoaded(
        allProducts: [_tProduct],
        displayedProducts: [_tProduct],
        isOffline: true,
      ));

      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          // First: same products, isOffline reset to false
          ProductLoaded(
            allProducts: [_tProduct],
            displayedProducts: [_tProduct],
            isOffline: false,
          ),
          // Then: freshly fetched products
          ProductLoaded(
            allProducts: _tProducts,
            displayedProducts: _tProducts,
            isOffline: false,
          ),
        ]),
      );

      bloc.add(const ProductRefreshRequested());
      await expectation;
      await bloc.close();
    });

    test(
        'emits [ProductLoading, ProductLoaded] when refresh from non-loaded state',
        () async {
      when(() => mockNetworkInfo.isConnected).thenAnswer((_) async => true);
      when(() => mockGetProducts(forceRefresh: any(named: 'forceRefresh')))
          .thenAnswer((_) async => Right(_tProducts));

      final bloc = buildBloc();
      final expectation = expectLater(
        bloc.stream,
        emitsInOrder([
          const ProductLoading(),
          ProductLoaded(
            allProducts: _tProducts,
            displayedProducts: _tProducts,
            isOffline: false,
          ),
        ]),
      );

      bloc.add(const ProductRefreshRequested());
      await expectation;
      await bloc.close();
    });
  });

  // ─── ProductSearchChanged ─────────────────────────────────────────────────

  group('ProductSearchChanged', () {
    test('filters displayedProducts by query (case-insensitive)', () async {
      final bloc = buildBloc();
      // ignore: invalid_use_of_visible_for_testing_member
      bloc.emit(ProductLoaded(
        allProducts: _tProducts,
        displayedProducts: _tProducts,
      ));

      final expectation = expectLater(
        bloc.stream,
        emits(
          ProductLoaded(
            allProducts: _tProducts,
            displayedProducts: [_tProduct],
            searchQuery: 'fjall',
          ),
        ),
      );

      bloc.add(const ProductSearchChanged('fjall'));
      await expectation;
      await bloc.close();
    });

    test('resets to all products when query is cleared', () async {
      final bloc = buildBloc();
      // ignore: invalid_use_of_visible_for_testing_member
      bloc.emit(ProductLoaded(
        allProducts: _tProducts,
        displayedProducts: [_tProduct],
        searchQuery: 'fjall',
      ));

      final expectation = expectLater(
        bloc.stream,
        emits(
          ProductLoaded(
            allProducts: _tProducts,
            displayedProducts: _tProducts,
            searchQuery: '',
          ),
        ),
      );

      bloc.add(const ProductSearchChanged(''));
      await expectation;
      await bloc.close();
    });

    test('does nothing when not in ProductLoaded state', () async {
      final bloc = buildBloc();

      bloc.add(const ProductSearchChanged('test'));
      await Future.delayed(Duration.zero);

      expect(bloc.state, isA<ProductInitial>());
      await bloc.close();
    });

    test('emits empty displayedProducts when no products match', () async {
      final bloc = buildBloc();
      // ignore: invalid_use_of_visible_for_testing_member
      bloc.emit(ProductLoaded(
        allProducts: _tProducts,
        displayedProducts: _tProducts,
      ));

      final expectation = expectLater(
        bloc.stream,
        emits(
          ProductLoaded(
            allProducts: _tProducts,
            displayedProducts: const [],
            searchQuery: 'xyz_no_match',
          ),
        ),
      );

      bloc.add(const ProductSearchChanged('xyz_no_match'));
      await expectation;
      await bloc.close();
    });
  });
}
