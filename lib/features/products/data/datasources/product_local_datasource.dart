import 'package:isar/isar.dart';
import 'package:platinumrx/core/errors/exceptions.dart';
import 'package:platinumrx/features/products/data/models/product_model.dart';
import 'package:platinumrx/features/products/data/models/sync_meta.dart';

abstract class ProductLocalDataSource {
  Future<List<ProductModel>> getCachedProducts();
  Future<void> cacheProducts(List<ProductModel> products);
  Future<DateTime?> getLastSyncTime();
  Future<List<ProductModel>> searchProducts(String query);
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  final Isar isar;

  ProductLocalDataSourceImpl(this.isar);

  @override
  Future<List<ProductModel>> getCachedProducts() async {
    try {
      return await isar.productModels.where().findAll();
    } catch (_) {
      throw const CacheException();
    }
  }

  @override
  Future<void> cacheProducts(List<ProductModel> products) async {
    try {
      await isar.writeTxn(() async {
        await isar.productModels.clear();
        await isar.productModels.putAll(products);

        final meta = SyncMeta()..lastSyncAt = DateTime.now();
        await isar.syncMetas.put(meta);
      });
    } catch (_) {
      throw const CacheException(message: 'Failed to cache products.');
    }
  }

  @override
  Future<DateTime?> getLastSyncTime() async {
    try {
      final meta = await isar.syncMetas.get(1);
      return meta?.lastSyncAt;
    } catch (_) {
      throw const CacheException();
    }
  }

  @override
  Future<List<ProductModel>> searchProducts(String query) async {
    try {
      final lower = query.toLowerCase();
      return await isar.productModels
          .filter()
          .titleContains(lower, caseSensitive: false)
          .findAll();
    } catch (_) {
      throw const CacheException();
    }
  }
}
