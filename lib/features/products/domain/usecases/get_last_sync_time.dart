import 'package:dartz/dartz.dart';
import 'package:platinumrx/core/errors/failures.dart';
import 'package:platinumrx/features/products/domain/repositories/product_repository.dart';

class GetLastSyncTime {
  final ProductRepository repository;

  GetLastSyncTime(this.repository);

  Future<Either<Failure, DateTime?>> call() {
    return repository.getLastSyncTime();
  }
}
