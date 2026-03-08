import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:platinumrx/core/constants/app_constants.dart';
import 'package:platinumrx/core/errors/exceptions.dart';
import 'package:platinumrx/features/products/data/models/product_model.dart';

abstract class ProductRemoteDataSource {
  Future<List<ProductModel>> fetchProducts();
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  final http.Client client;

  ProductRemoteDataSourceImpl(this.client);

  @override
  Future<List<ProductModel>> fetchProducts() async {
    final uri = Uri.parse(
      '${AppConstants.productsBaseUrl}${AppConstants.productsEndpoint}',
    );

    final response = await client.get(uri).timeout(
      const Duration(seconds: 10),
      onTimeout: () => throw const ServerException(message: 'Request timed out.'),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body) as List<dynamic>;
      return jsonList
          .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      throw ServerException(
        message: 'Server returned ${response.statusCode}.',
      );
    }
  }
}
