import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:platinumrx/core/theme/app_theme.dart';
import 'package:platinumrx/core/widgets/cart_badge_icon.dart';
import 'package:platinumrx/core/widgets/empty_state_view.dart';
import 'package:platinumrx/core/widgets/loading_shimmer.dart';
import 'package:platinumrx/core/widgets/offline_banner.dart';
import 'package:platinumrx/features/products/domain/entities/product.dart';
import 'package:platinumrx/features/products/presentation/bloc/product_bloc.dart';
import 'package:platinumrx/features/products/presentation/widgets/product_card.dart';
import 'package:platinumrx/features/products/presentation/widgets/product_search_bar.dart';

class ProductListScreen extends StatelessWidget {
  final VoidCallback onCartTap;

  const ProductListScreen({super.key, required this.onCartTap});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            _AppBar(onCartTap: onCartTap),
            _SearchAndFilters(),
            _OfflineBannerSlot(),
            Expanded(child: _ProductBody()),
          ],
        ),
      ),
    );
  }
}

// ── AppBar ────────────────────────────────────────────────────────────────────

class _AppBar extends StatelessWidget {
  final VoidCallback onCartTap;

  const _AppBar({required this.onCartTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.medical_services_rounded,
                color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 8),
          RichText(
            text: const TextSpan(
              children: [
                TextSpan(
                  text: 'Platinum',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextSpan(
                  text: 'Rx',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          CartBadgeIcon(onTap: onCartTap),
        ],
      ),
    );
  }
}

// ── Search + Category chips ───────────────────────────────────────────────────

class _SearchAndFilters extends StatelessWidget {
  final List<String> _categories = const [
    'All Items',
    'Prescription',
    'Daily Wellness',
    'Baby Care',
    'Vitamins',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Column(
        children: [
          const ProductSearchBar(),
          const SizedBox(height: 12),
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => _CategoryChip(
                label: _categories[i],
                isActive: i == 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool isActive;

  const _CategoryChip({required this.label, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? AppColors.primary : AppColors.backgroundLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isActive ? Colors.white : AppColors.textSecondary,
        ),
      ),
    );
  }
}

// ── Offline Banner ────────────────────────────────────────────────────────────

class _OfflineBannerSlot extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocSelector<ProductBloc, ProductState, _BannerData>(
      selector: (state) {
        if (state is ProductLoaded && state.isOffline) {
          return _BannerData(show: true, lastSyncAt: state.lastSyncAt);
        }
        return const _BannerData(show: false);
      },
      builder: (context, data) {
        if (!data.show) return const SizedBox.shrink();
        return OfflineBanner(
          lastSyncAt: data.lastSyncAt,
          onRefresh: () =>
              context.read<ProductBloc>().add(const ProductRefreshRequested()),
        );
      },
    );
  }
}

class _BannerData {
  final bool show;
  final DateTime? lastSyncAt;

  const _BannerData({required this.show, this.lastSyncAt});
}

// ── Product list body ─────────────────────────────────────────────────────────

class _ProductBody extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductBloc, ProductState>(
      builder: (context, state) {
        return switch (state) {
          ProductInitial() || ProductLoading() => const ProductListShimmer(),
          ProductLoaded(displayedProducts: final products) =>
            products.isEmpty
                ? EmptyStateView(
                    type: EmptyStateType.noResults,
                    onAction: () => context
                        .read<ProductBloc>()
                        .add(const ProductLoadRequested()),
                  )
                : _ProductList(products: products),
          ProductError(message: final msg) => EmptyStateView(
              type: EmptyStateType.error,
              subtitle: msg,
              onAction: () => context
                  .read<ProductBloc>()
                  .add(const ProductLoadRequested()),
            ),
        };
      },
    );
  }
}

class _ProductList extends StatelessWidget {
  final List<Product> products;

  const _ProductList({required this.products});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async {
        context.read<ProductBloc>().add(const ProductRefreshRequested());
        // Wait for state change
        await Future.delayed(const Duration(milliseconds: 800));
      },
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) => ProductCard(product: products[i]),
      ),
    );
  }
}
