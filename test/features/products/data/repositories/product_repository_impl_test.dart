import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:platinumrx/core/errors/exceptions.dart';
import 'package:platinumrx/core/errors/failures.dart';
import 'package:platinumrx/core/network/network_info.dart';
import 'package:platinumrx/features/products/data/datasources/product_local_datasource.dart';
import 'package:platinumrx/features/products/data/datasources/product_remote_datasource.dart';
import 'package:platinumrx/features/products/data/models/product_model.dart';
import 'package:platinumrx/features/products/data/repositories/product_repository_impl.dart';
import 'package:platinumrx/features/products/domain/entities/product.dart';

class MockRemoteDataSource extends Mock implements ProductRemoteDataSource {}

class MockLocalDataSource extends Mock implements ProductLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

ProductModel _makeModel({int productId = 1, String title = 'Test Product'}) {
  return ProductModel()
    ..productId = productId
    ..title = title
    ..price = 9.99
    ..description = 'A test product description'
    ..category = 'electronics'
    ..imageUrl = 'https://example.com/image.jpg'
    ..ratingRate = 4.5
    ..ratingCount = 120
    ..cachedAt = DateTime.now();
}

const _tProduct = Product(
  id: 1,
  title: 'Test Product',
  price: 9.99,
  description: 'A test product description',
  category: 'electronics',
  imageUrl: 'https://example.com/image.jpg',
  ratingRate: 4.5,
  ratingCount: 120,
);

/// Unwraps a Right and asserts its product list equals [expected].
/// Uses Flutter's expect so list items are deep-compared via Equatable.
void _expectProducts(Either result, List<Product> expected) {
  expect(result.isRight(), isTrue, reason: 'Expected Right but got Left');
  result.fold(
    (_) => fail('Expected Right'),
    (products) => expect(products, expected),
  );
}

void main() {
  late MockRemoteDataSource mockRemote;
  late MockLocalDataSource mockLocal;
  late MockNetworkInfo mockNetwork;
  late ProductRepositoryImpl repository;

  setUp(() {
    mockRemote = MockRemoteDataSource();
    mockLocal = MockLocalDataSource();
    mockNetwork = MockNetworkInfo();
    repository = ProductRepositoryImpl(
      remoteDataSource: mockRemote,
      localDataSource: mockLocal,
      networkInfo: mockNetwork,
    );
    registerFallbackValue(<ProductModel>[]);
  });

  // ─── getProducts ──────────────────────────────────────────────────────────

  group('getProducts', () {
    group('when online', () {
      setUp(() {
        when(() => mockNetwork.isConnected).thenAnswer((_) async => true);
      });

      test('fetches remote when cache is stale, caches result, returns products',
          () async {
        final staleTime = DateTime.now().subtract(const Duration(hours: 1));
        final tModel = _makeModel();
        when(() => mockLocal.getLastSyncTime())
            .thenAnswer((_) async => staleTime);
        when(() => mockRemote.fetchProducts())
            .thenAnswer((_) async => [tModel]);
        when(() => mockLocal.cacheProducts(any())).thenAnswer((_) async {});

        final result = await repository.getProducts();

        _expectProducts(result, [_tProduct]);
        verify(() => mockRemote.fetchProducts()).called(1);
        verify(() => mockLocal.cacheProducts(any())).called(1);
      });

      test('serves from cache when cache is fresh', () async {
        final freshTime = DateTime.now();
        final tModel = _makeModel();
        when(() => mockLocal.getLastSyncTime())
            .thenAnswer((_) async => freshTime);
        when(() => mockLocal.getCachedProducts())
            .thenAnswer((_) async => [tModel]);

        final result = await repository.getProducts();

        _expectProducts(result, [_tProduct]);
        verifyNever(() => mockRemote.fetchProducts());
      });

      test('forceRefresh ignores fresh cache and fetches remote', () async {
        final freshTime = DateTime.now();
        final tModel = _makeModel();
        when(() => mockLocal.getLastSyncTime())
            .thenAnswer((_) async => freshTime);
        when(() => mockRemote.fetchProducts())
            .thenAnswer((_) async => [tModel]);
        when(() => mockLocal.cacheProducts(any())).thenAnswer((_) async {});

        final result = await repository.getProducts(forceRefresh: true);

        _expectProducts(result, [_tProduct]);
        verify(() => mockRemote.fetchProducts()).called(1);
      });

      test('falls back to cache when remote throws ServerException', () async {
        final staleTime = DateTime.now().subtract(const Duration(hours: 1));
        final tModel = _makeModel();
        when(() => mockLocal.getLastSyncTime())
            .thenAnswer((_) async => staleTime);
        when(() => mockRemote.fetchProducts())
            .thenThrow(const ServerException(message: 'Server error'));
        when(() => mockLocal.getCachedProducts())
            .thenAnswer((_) async => [tModel]);

        final result = await repository.getProducts();

        _expectProducts(result, [_tProduct]);
        verify(() => mockLocal.getCachedProducts()).called(1);
      });

      test('returns NetworkFailure when remote throws and cache is empty',
          () async {
        final staleTime = DateTime.now().subtract(const Duration(hours: 1));
        when(() => mockLocal.getLastSyncTime())
            .thenAnswer((_) async => staleTime);
        when(() => mockRemote.fetchProducts())
            .thenThrow(const ServerException(message: 'Server error'));
        when(() => mockLocal.getCachedProducts()).thenAnswer((_) async => []);

        final result = await repository.getProducts();

        expect(result.isLeft(), isTrue);
        result.fold(
          (f) => expect(f, isA<NetworkFailure>()),
          (_) => fail('Expected Left(NetworkFailure)'),
        );
      });
    });

    group('when offline', () {
      setUp(() {
        when(() => mockNetwork.isConnected).thenAnswer((_) async => false);
      });

      test('returns cached products when available', () async {
        final tModel = _makeModel();
        when(() => mockLocal.getCachedProducts())
            .thenAnswer((_) async => [tModel]);

        final result = await repository.getProducts();

        _expectProducts(result, [_tProduct]);
        verifyNever(() => mockRemote.fetchProducts());
      });

      test('returns NetworkFailure when cache is empty', () async {
        when(() => mockLocal.getCachedProducts()).thenAnswer((_) async => []);

        final result = await repository.getProducts();

        expect(result.isLeft(), isTrue);
        result.fold(
          (f) => expect(f, isA<NetworkFailure>()),
          (_) => fail('Expected Left(NetworkFailure)'),
        );
      });
    });
  });

  // ─── searchProducts ───────────────────────────────────────────────────────

  group('searchProducts', () {
    test('returns all cached products when query is empty', () async {
      final tModel = _makeModel();
      when(() => mockLocal.getCachedProducts())
          .thenAnswer((_) async => [tModel]);

      final result = await repository.searchProducts('');

      _expectProducts(result, [_tProduct]);
      verify(() => mockLocal.getCachedProducts()).called(1);
      verifyNever(() => mockLocal.searchProducts(any()));
    });

    test('delegates to local search for non-empty query', () async {
      final tModel = _makeModel();
      when(() => mockLocal.searchProducts(any()))
          .thenAnswer((_) async => [tModel]);

      final result = await repository.searchProducts('test');

      _expectProducts(result, [_tProduct]);
      verify(() => mockLocal.searchProducts('test')).called(1);
    });

    test('returns CacheFailure on CacheException', () async {
      when(() => mockLocal.getCachedProducts())
          .thenThrow(const CacheException(message: 'DB error'));

      final result = await repository.searchProducts('');

      expect(result.isLeft(), isTrue);
      result.fold(
        (f) {
          expect(f, isA<CacheFailure>());
          expect(f.message, 'DB error');
        },
        (_) => fail('Expected Left(CacheFailure)'),
      );
    });
  });

  // ─── getLastSyncTime ──────────────────────────────────────────────────────

  group('getLastSyncTime', () {
    test('returns Right with DateTime on success', () async {
      final tTime = DateTime(2025, 1, 1, 12);
      when(() => mockLocal.getLastSyncTime()).thenAnswer((_) async => tTime);

      final result = await repository.getLastSyncTime();

      expect(result.isRight(), isTrue);
      result.fold(
        (_) => fail('Expected Right'),
        (time) => expect(time, tTime),
      );
    });

    test('returns CacheFailure on CacheException', () async {
      when(() => mockLocal.getLastSyncTime())
          .thenThrow(const CacheException(message: 'Cache read failed'));

      final result = await repository.getLastSyncTime();

      expect(result.isLeft(), isTrue);
      result.fold(
        (f) {
          expect(f, isA<CacheFailure>());
          expect(f.message, 'Cache read failed');
        },
        (_) => fail('Expected Left(CacheFailure)'),
      );
    });
  });
}
