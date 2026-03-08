class AppConstants {
  AppConstants._();

  static const String productsBaseUrl = 'https://fakestoreapi.com';
  static const String productsEndpoint = '/products';

  /// How long cached products are considered fresh before re-fetching
  static const Duration cacheTtl = Duration(minutes: 30);
}
