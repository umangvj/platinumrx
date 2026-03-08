import 'package:isar/isar.dart';
import 'package:platinumrx/core/errors/exceptions.dart';
import 'package:platinumrx/features/cart/data/models/cart_item_model.dart';

abstract class CartLocalDataSource {
  Future<List<CartItemModel>> getCartItems();
  Future<void> upsertItem(CartItemModel item);
  Future<void> deleteItem(int productId);
  Future<void> clearAll();
}

class CartLocalDataSourceImpl implements CartLocalDataSource {
  final Isar isar;

  CartLocalDataSourceImpl(this.isar);

  @override
  Future<List<CartItemModel>> getCartItems() async {
    try {
      return await isar.cartItemModels.where().findAll();
    } catch (_) {
      throw const CacheException(message: 'Failed to load cart.');
    }
  }

  @override
  Future<void> upsertItem(CartItemModel item) async {
    try {
      await isar.writeTxn(() async {
        // Find existing row by productId to preserve the Isar auto-id
        final existing = await isar.cartItemModels
            .filter()
            .productIdEqualTo(item.productId)
            .findFirst();
        if (existing != null) {
          item.id = existing.id;
        }
        await isar.cartItemModels.put(item);
      });
    } catch (_) {
      throw const CacheException(message: 'Failed to update cart item.');
    }
  }

  @override
  Future<void> deleteItem(int productId) async {
    try {
      await isar.writeTxn(() async {
        await isar.cartItemModels
            .filter()
            .productIdEqualTo(productId)
            .deleteAll();
      });
    } catch (_) {
      throw const CacheException(message: 'Failed to remove cart item.');
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      await isar.writeTxn(() async {
        await isar.cartItemModels.clear();
      });
    } catch (_) {
      throw const CacheException(message: 'Failed to clear cart.');
    }
  }
}
