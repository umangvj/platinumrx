import 'package:dartz/dartz.dart';
import 'package:platinumrx/core/errors/failures.dart';
import 'package:platinumrx/features/products/domain/entities/product.dart';
import 'package:platinumrx/features/products/domain/repositories/product_repository.dart';

class SearchProducts {
  final ProductRepository repository;

  SearchProducts(this.repository);

  Future<Either<Failure, List<Product>>> call(String query) {
    return repository.searchProducts(query);
  }
}
