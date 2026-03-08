import 'package:isar/isar.dart';
import 'package:platinumrx/features/products/domain/entities/product.dart';

part 'product_model.g.dart';

@collection
class ProductModel {
  ProductModel();

  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late int productId;

  late String title;
  late double price;
  late String description;
  late String category;
  late String imageUrl;
  late double ratingRate;
  late int ratingCount;
  late DateTime cachedAt;

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final model = ProductModel();
    model.productId = json['id'] as int;
    model.title = json['title'] as String;
    model.price = (json['price'] as num).toDouble();
    model.description = json['description'] as String;
    model.category = json['category'] as String;
    model.imageUrl = json['image'] as String;
    model.ratingRate =
        ((json['rating'] as Map<String, dynamic>)['rate'] as num).toDouble();
    model.ratingCount =
        (json['rating'] as Map<String, dynamic>)['count'] as int;
    model.cachedAt = DateTime.now();
    return model;
  }

  Product toEntity() {
    return Product(
      id: productId,
      title: title,
      price: price,
      description: description,
      category: category,
      imageUrl: imageUrl,
      ratingRate: ratingRate,
      ratingCount: ratingCount,
    );
  }

  static ProductModel fromEntity(Product product) {
    final model = ProductModel();
    model.productId = product.id;
    model.title = product.title;
    model.price = product.price;
    model.description = product.description;
    model.category = product.category;
    model.imageUrl = product.imageUrl;
    model.ratingRate = product.ratingRate;
    model.ratingCount = product.ratingCount;
    model.cachedAt = DateTime.now();
    return model;
  }
}
