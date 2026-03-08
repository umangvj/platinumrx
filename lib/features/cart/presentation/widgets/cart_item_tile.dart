import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:platinumrx/core/theme/app_theme.dart';
import 'package:platinumrx/core/widgets/quantity_stepper.dart';
import 'package:platinumrx/features/cart/domain/entities/cart_item.dart';
import 'package:platinumrx/features/cart/presentation/bloc/cart_bloc.dart';

class CartItemTile extends StatelessWidget {
  final CartItem item;

  const CartItemTile({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: item.imageUrl,
              width: 64,
              height: 64,
              fit: BoxFit.contain,
              placeholder: (_, _) =>
                  Container(width: 64, height: 64, color: AppColors.backgroundLight),
              errorWidget: (_, _, _) => Container(
                width: 64,
                height: 64,
                color: AppColors.backgroundLight,
                child: const Icon(Icons.medication_outlined,
                    color: AppColors.textHint, size: 24),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    _DeleteButton(productId: item.productId),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '\$${item.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                QuantityStepper(
                  quantity: item.quantity,
                  compact: true,
                  onDecrement: () => context.read<CartBloc>().add(
                        CartItemQuantityChanged(
                          productId: item.productId,
                          quantity: item.quantity - 1,
                        ),
                      ),
                  onIncrement: () => context.read<CartBloc>().add(
                        CartItemQuantityChanged(
                          productId: item.productId,
                          quantity: item.quantity + 1,
                        ),
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  final int productId;

  const _DeleteButton({required this.productId});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () =>
          context.read<CartBloc>().add(CartItemRemoved(productId)),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: AppColors.backgroundLight,
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Icon(Icons.delete_outline_rounded,
            size: 16, color: AppColors.textSecondary),
      ),
    );
  }
}
