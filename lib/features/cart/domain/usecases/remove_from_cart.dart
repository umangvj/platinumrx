import 'package:dartz/dartz.dart';
import 'package:platinumrx/core/errors/failures.dart';
import 'package:platinumrx/features/cart/domain/repositories/cart_repository.dart';

class RemoveFromCart {
  final CartRepository repository;

  RemoveFromCart(this.repository);

  Future<Either<Failure, void>> call(int productId) {
    return repository.removeItem(productId);
  }
}
