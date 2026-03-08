import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:platinumrx/core/theme/app_theme.dart';
import 'package:platinumrx/core/widgets/empty_state_view.dart';
import 'package:platinumrx/features/cart/domain/entities/cart_item.dart';
import 'package:platinumrx/features/cart/presentation/bloc/cart_bloc.dart';
import 'package:platinumrx/features/cart/presentation/widgets/cart_item_tile.dart';
import 'package:platinumrx/features/cart/presentation/widgets/cart_summary_bar.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback onBack;

  const CartScreen({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            _CartAppBar(onBack: onBack),
            const _StepIndicator(),
            const Divider(height: 1),
            Expanded(child: _CartBody()),
          ],
        ),
      ),
    );
  }
}

// ── AppBar ────────────────────────────────────────────────────────────────────

class _CartAppBar extends StatelessWidget {
  final VoidCallback onBack;

  const _CartAppBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: onBack,
            color: AppColors.textPrimary,
          ),
          const Text(
            'Your Cart',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          BlocBuilder<CartBloc, CartState>(
            builder: (context, state) {
              if (state is CartLoaded && state.items.isNotEmpty) {
                return TextButton(
                  onPressed: () =>
                      context.read<CartBloc>().add(const CartCleared()),
                  child: const Text(
                    'Empty',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}

// ── Step indicator ────────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  const _StepIndicator();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: [
          _Step(number: 1, label: 'Cart', isActive: true),
          _StepConnector(),
          _Step(number: 2, label: 'Address', isActive: false),
          _StepConnector(),
          _Step(number: 3, label: 'Payment', isActive: false),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final int number;
  final String label;
  final bool isActive;

  const _Step({
    required this.number,
    required this.label,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? AppColors.primary : AppColors.backgroundLight,
            border: Border.all(
              color: isActive ? AppColors.primary : AppColors.divider,
              width: 1.5,
            ),
          ),
          child: Center(
            child: Text(
              '$number',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: isActive ? Colors.white : AppColors.textHint,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isActive ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _StepConnector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 1.5,
        margin: const EdgeInsets.only(bottom: 20),
        color: AppColors.divider,
      ),
    );
  }
}

// ── Cart body ─────────────────────────────────────────────────────────────────

class _CartBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartBloc, CartState>(
      builder: (context, state) {
        return switch (state) {
          CartInitial() || CartLoading() => const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          CartLoaded(items: final items) when items.isEmpty => EmptyStateView(
              type: EmptyStateType.emptyCart,
            ),
          CartLoaded(
            items: final items,
            totalPrice: final total,
          ) =>
            _CartContent(items: items, total: total),
          CartError(message: final msg) => EmptyStateView(
              type: EmptyStateType.error,
              subtitle: msg,
            ),
        };
      },
    );
  }
}

class _CartContent extends StatelessWidget {
  final List<CartItem> items;
  final double total;

  const _CartContent({required this.items, required this.total});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            itemCount: items.length + 1, // +1 for promo code
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (_, i) {
              if (i < items.length) return CartItemTile(item: items[i]);
              return const _PromoCodeField();
            },
          ),
        ),
        CartSummaryBar(
          subtotal: total,
          deliveryFee: 0,
          onCheckout: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Checkout coming soon!'),
                backgroundColor: AppColors.primary,
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
        ),
      ],
    );
  }
}

// ── Promo code ────────────────────────────────────────────────────────────────

class _PromoCodeField extends StatelessWidget {
  const _PromoCodeField();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.local_offer_outlined,
              size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          const Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Apply promo code',
                border: InputBorder.none,
                filled: false,
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
              style: TextStyle(fontSize: 13),
            ),
          ),
          TextButton(
            onPressed: () {},
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'APPLY',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
