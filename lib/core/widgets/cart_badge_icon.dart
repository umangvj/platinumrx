import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:platinumrx/core/theme/app_theme.dart';
import 'package:platinumrx/features/cart/presentation/bloc/cart_bloc.dart';

class CartBadgeIcon extends StatelessWidget {
  final VoidCallback onTap;

  const CartBadgeIcon({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<CartBloc, CartState, int>(
      selector: (state) => state is CartLoaded ? state.totalItems : 0,
      builder: (context, count) {
        return IconButton(
          onPressed: onTap,
          icon: Badge(
            isLabelVisible: count > 0,
            label: Text(
              count > 99 ? '99+' : '$count',
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800),
            ),
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.shopping_cart_outlined),
          ),
        );
      },
    );
  }
}
