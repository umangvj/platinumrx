import 'package:dartz/dartz.dart';
import 'package:platinumrx/core/constants/app_constants.dart';
import 'package:platinumrx/core/errors/exceptions.dart';
import 'package:platinumrx/core/errors/failures.dart';
import 'package:platinumrx/core/network/network_info.dart';
import 'package:platinumrx/core/utils/date_utils.dart';
import 'package:platinumrx/features/products/data/datasources/product_local_datasource.dart';
import 'package:platinumrx/features/products/data/datasources/product_remote_datasource.dart';
import 'package:platinumrx/features/products/domain/entities/product.dart';
import 'package:platinumrx/features/products/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final ProductLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  Future<Either<Failure, List<Product>>> getProducts({bool forceRefresh = false}) async {
    final isOnline = await networkInfo.isConnected;

    if (isOnline) {
      final lastSync = await localDataSource.getLastSyncTime();
      final cacheIsStale = forceRefresh ||
          lastSync == null ||
          AppDateUtils.isExpired(lastSync, AppConstants.cacheTtl);

      if (cacheIsStale) {
        try {
          final remoteModels = await remoteDataSource.fetchProducts();
          await localDataSource.cacheProducts(remoteModels);
          return Right(remoteModels.map((m) => m.toEntity()).toList());
        } on ServerException catch (e) {
          // Remote failed — fall back to cache if available
          return _getCachedOrFailure(e.message);
        }
      }
    }

    // Offline or cache is fresh — serve from local
    return _getCachedOrFailure('No internet connection and no cached data.');
  }

  @override
  Future<Either<Failure, List<Product>>> searchProducts(String query) async {
    try {
      if (query.trim().isEmpty) {
        final cached = await localDataSource.getCachedProducts();
        return Right(cached.map((m) => m.toEntity()).toList());
      }
      final results = await localDataSource.searchProducts(query);
      return Right(results.map((m) => m.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, DateTime?>> getLastSyncTime() async {
    try {
      final time = await localDataSource.getLastSyncTime();
      return Right(time);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  Future<Either<Failure, List<Product>>> _getCachedOrFailure(
    String fallbackMessage,
  ) async {
    try {
      final cached = await localDataSource.getCachedProducts();
      if (cached.isEmpty) {
        return Left(NetworkFailure(fallbackMessage));
      }
      return Right(cached.map((m) => m.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
