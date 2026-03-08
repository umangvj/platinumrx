import 'package:dartz/dartz.dart';
import 'package:platinumrx/core/errors/exceptions.dart';
import 'package:platinumrx/core/errors/failures.dart';
import 'package:platinumrx/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:platinumrx/features/cart/data/models/cart_item_model.dart';
import 'package:platinumrx/features/cart/domain/entities/cart_item.dart';
import 'package:platinumrx/features/cart/domain/repositories/cart_repository.dart';

class CartRepositoryImpl implements CartRepository {
  final CartLocalDataSource localDataSource;

  CartRepositoryImpl({required this.localDataSource});

  @override
  Future<Either<Failure, List<CartItem>>> getCartItems() async {
    try {
      final models = await localDataSource.getCartItems();
      return Right(models.map((m) => m.toEntity()).toList());
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> addOrUpdateItem(CartItem item) async {
    try {
      await localDataSource.upsertItem(CartItemModel.fromEntity(item));
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> removeItem(int productId) async {
    try {
      await localDataSource.deleteItem(productId);
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> clearCart() async {
    try {
      await localDataSource.clearAll();
      return const Right(null);
    } on CacheException catch (e) {
      return Left(CacheFailure(e.message));
    }
  }
}
