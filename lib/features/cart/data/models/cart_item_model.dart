import 'package:isar/isar.dart';
import 'package:platinumrx/features/cart/domain/entities/cart_item.dart';

part 'cart_item_model.g.dart';

@collection
class CartItemModel {
  CartItemModel();

  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late int productId;

  late String title;
  late double price;
  late String imageUrl;
  late int quantity;

  CartItem toEntity() {
    return CartItem(
      productId: productId,
      title: title,
      price: price,
      imageUrl: imageUrl,
      quantity: quantity,
    );
  }

  static CartItemModel fromEntity(CartItem item) {
    final model = CartItemModel();
    model.productId = item.productId;
    model.title = item.title;
    model.price = item.price;
    model.imageUrl = item.imageUrl;
    model.quantity = item.quantity;
    return model;
  }
}
