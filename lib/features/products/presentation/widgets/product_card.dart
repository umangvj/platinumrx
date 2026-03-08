import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:platinumrx/core/theme/app_theme.dart';
import 'package:platinumrx/core/widgets/quantity_stepper.dart';
import 'package:platinumrx/features/cart/domain/entities/cart_item.dart';
import 'package:platinumrx/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:platinumrx/features/products/domain/entities/product.dart';

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CartBloc, CartState, int>(
      selector: (state) {
        if (state is CartLoaded) {
          final match = state.items.where((i) => i.productId == product.id);
          return match.isEmpty ? 0 : match.first.quantity;
        }
        return 0;
      },
      builder: (context, quantity) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ProductImage(imageUrl: product.imageUrl),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CategoryTag(category: product.category),
                      const SizedBox(height: 4),
                      Text(
                        product.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        product.description,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                          height: 1.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          QuantityStepper(
                            quantity: quantity,
                            compact: true,
                            onDecrement: () => _onDecrement(context, quantity),
                            onIncrement: () => _onIncrement(context, quantity),
                          ),
                          const Spacer(),
                          _PriceAndAddButton(
                            product: product,
                            quantity: quantity,
                            onAdd: () => _onIncrement(context, 0),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _onIncrement(BuildContext context, int currentQty) {
    final cartBloc = context.read<CartBloc>();
    if (currentQty == 0) {
      cartBloc.add(CartItemAdded(CartItem(
        productId: product.id,
        title: product.title,
        price: product.price,
        imageUrl: product.imageUrl,
        quantity: 1,
      )));
    } else {
      cartBloc.add(CartItemQuantityChanged(
        productId: product.id,
        quantity: currentQty + 1,
      ));
    }
  }

  void _onDecrement(BuildContext context, int currentQty) {
    context.read<CartBloc>().add(CartItemQuantityChanged(
          productId: product.id,
          quantity: currentQty - 1,
        ));
  }
}

class _ProductImage extends StatelessWidget {
  final String imageUrl;

  const _ProductImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: 88,
        height: 88,
        fit: BoxFit.contain,
        placeholder: (_, _) => Container(
          width: 88,
          height: 88,
          color: AppColors.backgroundLight,
        ),
        errorWidget: (_, _, _) => Container(
          width: 88,
          height: 88,
          color: AppColors.backgroundLight,
          child: const Icon(Icons.medication_outlined,
              color: AppColors.textHint, size: 32),
        ),
      ),
    );
  }
}

class _CategoryTag extends StatelessWidget {
  final String category;

  const _CategoryTag({required this.category});

  static Color _colorFor(String category) {
    return switch (category.toLowerCase()) {
      'electronics' => const Color(0xFF3B82F6),
      "men's clothing" => const Color(0xFF10B981),
      "women's clothing" => const Color(0xFFF59E0B),
      'jewelery' => const Color(0xFF8B5CF6),
      _ => AppColors.primary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final color = _colorFor(category);
    return Text(
      category.toUpperCase(),
      style: TextStyle(
        fontSize: 9,
        fontWeight: FontWeight.w800,
        color: color,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _PriceAndAddButton extends StatelessWidget {
  final Product product;
  final int quantity;
  final VoidCallback onAdd;

  const _PriceAndAddButton({
    required this.product,
    required this.quantity,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          '\$${product.price.toStringAsFixed(2)}',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          height: 30,
          child: ElevatedButton.icon(
            onPressed: onAdd,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              minimumSize: Size.zero,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.add, size: 14),
            label: const Text('Add', style: TextStyle(fontSize: 12)),
          ),
        ),
      ],
    );
  }
}
