import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:platinumrx/core/errors/exceptions.dart';
import 'package:platinumrx/features/products/data/datasources/product_remote_datasource.dart';
import 'package:platinumrx/features/products/data/models/product_model.dart';

class MockHttpClient extends Mock implements http.Client {}

const _tProductJson = [
  {
    'id': 1,
    'title': 'Test Product',
    'price': 9.99,
    'description': 'A test product description',
    'category': 'electronics',
    'image': 'https://example.com/image.jpg',
    'rating': {'rate': 4.5, 'count': 120},
  },
];

void main() {
  late MockHttpClient mockClient;
  late ProductRemoteDataSourceImpl dataSource;

  setUp(() {
    mockClient = MockHttpClient();
    dataSource = ProductRemoteDataSourceImpl(mockClient);
    registerFallbackValue(Uri.parse('https://fakestoreapi.com/products'));
  });

  group('ProductRemoteDataSource.fetchProducts', () {
    test('returns a list of ProductModel on HTTP 200', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response(json.encode(_tProductJson), 200),
      );

      final result = await dataSource.fetchProducts();

      expect(result, isA<List<ProductModel>>());
      expect(result.length, 1);
      expect(result.first.productId, 1);
      expect(result.first.title, 'Test Product');
      expect(result.first.price, 9.99);
      expect(result.first.imageUrl, 'https://example.com/image.jpg');
      expect(result.first.ratingRate, 4.5);
      expect(result.first.ratingCount, 120);
    });

    test('throws ServerException on HTTP 404', () {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response('Not found', 404),
      );

      expect(
        () => dataSource.fetchProducts(),
        throwsA(isA<ServerException>()),
      );
    });

    test('throws ServerException on HTTP 500', () {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response('Internal Server Error', 500),
      );

      expect(
        () => dataSource.fetchProducts(),
        throwsA(isA<ServerException>()),
      );
    });

    test('calls the correct endpoint', () async {
      when(() => mockClient.get(any())).thenAnswer(
        (_) async => http.Response(json.encode(_tProductJson), 200),
      );

      await dataSource.fetchProducts();

      final captured = verify(() => mockClient.get(captureAny())).captured;
      expect(
        captured.single.toString(),
        'https://fakestoreapi.com/products',
      );
    });
  });
}
