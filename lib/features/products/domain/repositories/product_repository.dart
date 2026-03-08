import 'package:dartz/dartz.dart';
import 'package:platinumrx/core/errors/failures.dart';
import 'package:platinumrx/features/products/domain/entities/product.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<Product>>> getProducts({bool forceRefresh = false});
  Future<Either<Failure, List<Product>>> searchProducts(String query);
  Future<Either<Failure, DateTime?>> getLastSyncTime();
}
