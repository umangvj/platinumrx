import 'package:dartz/dartz.dart';
import 'package:platinumrx/core/errors/failures.dart';
import 'package:platinumrx/features/cart/domain/entities/cart_item.dart';
import 'package:platinumrx/features/cart/domain/repositories/cart_repository.dart';

class UpdateCartItem {
  final CartRepository repository;

  UpdateCartItem(this.repository);

  Future<Either<Failure, void>> call(CartItem item) {
    return repository.addOrUpdateItem(item);
  }
}
