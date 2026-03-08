import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'package:platinumrx/core/network/network_info.dart';
import 'package:platinumrx/features/cart/data/datasources/cart_local_datasource.dart';
import 'package:platinumrx/features/cart/data/models/cart_item_model.dart';
import 'package:platinumrx/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:platinumrx/features/cart/domain/repositories/cart_repository.dart';
import 'package:platinumrx/features/cart/domain/usecases/add_to_cart.dart';
import 'package:platinumrx/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:platinumrx/features/cart/domain/usecases/update_cart_item.dart';
import 'package:platinumrx/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:platinumrx/features/products/data/datasources/product_local_datasource.dart';
import 'package:platinumrx/features/products/data/datasources/product_remote_datasource.dart';
import 'package:platinumrx/features/products/data/models/product_model.dart';
import 'package:platinumrx/features/products/data/models/sync_meta.dart';
import 'package:platinumrx/features/products/data/repositories/product_repository_impl.dart';
import 'package:platinumrx/features/products/domain/repositories/product_repository.dart';
import 'package:platinumrx/features/products/domain/usecases/get_last_sync_time.dart';
import 'package:platinumrx/features/products/domain/usecases/get_products.dart';
import 'package:platinumrx/features/products/domain/usecases/search_products.dart';
import 'package:platinumrx/features/products/presentation/bloc/product_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // ─── Isar ────────────────────────────────────────────────────────────────
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [ProductModelSchema, CartItemModelSchema, SyncMetaSchema],
    directory: dir.path,
  );
  sl.registerSingleton<Isar>(isar);

  // ─── External ────────────────────────────────────────────────────────────
  sl.registerLazySingleton(() => http.Client());
  sl.registerLazySingleton(() => Connectivity());

  // ─── Core ─────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(sl()),
  );

  // ─── Products: Data sources ───────────────────────────────────────────────
  sl.registerLazySingleton<ProductRemoteDataSource>(
    () => ProductRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ProductLocalDataSource>(
    () => ProductLocalDataSourceImpl(sl()),
  );

  // ─── Products: Repository ─────────────────────────────────────────────────
  sl.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(
      remoteDataSource: sl(),
      localDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  // ─── Products: Use cases ──────────────────────────────────────────────────
  sl.registerLazySingleton(() => GetProducts(sl()));
  sl.registerLazySingleton(() => SearchProducts(sl()));
  sl.registerLazySingleton(() => GetLastSyncTime(sl()));

  // ─── Products: Bloc ───────────────────────────────────────────────────────
  sl.registerFactory(
    () => ProductBloc(
      getProducts: sl(),
      searchProducts: sl(),
      networkInfo: sl(),
      getLastSyncTime: sl(),
    ),
  );

  // ─── Cart: Data source ────────────────────────────────────────────────────
  sl.registerLazySingleton<CartLocalDataSource>(
    () => CartLocalDataSourceImpl(sl()),
  );

  // ─── Cart: Repository ─────────────────────────────────────────────────────
  sl.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(localDataSource: sl()),
  );

  // ─── Cart: Use cases ──────────────────────────────────────────────────────
  sl.registerLazySingleton(() => AddToCart(sl()));
  sl.registerLazySingleton(() => UpdateCartItem(sl()));
  sl.registerLazySingleton(() => RemoveFromCart(sl()));

  // ─── Cart: Bloc ───────────────────────────────────────────────────────────
  sl.registerFactory(
    () => CartBloc(
      cartRepository: sl(),
      addToCart: sl(),
      updateCartItem: sl(),
      removeFromCart: sl(),
    ),
  );
}
