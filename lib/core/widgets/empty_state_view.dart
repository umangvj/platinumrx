import 'package:flutter/material.dart';
import 'package:platinumrx/core/theme/app_theme.dart';

enum EmptyStateType { noResults, error, offline, emptyCart }

class EmptyStateView extends StatelessWidget {
  final EmptyStateType type;
  final String? title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyStateView({
    super.key,
    required this.type,
    this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: Icon(_icon, size: 36, color: AppColors.primary),
            ),
            const SizedBox(height: 20),
            Text(
              title ?? _defaultTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle ?? _defaultSubtitle,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (onAction != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                child: Text(actionLabel ?? _defaultActionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }

  IconData get _icon => switch (type) {
        EmptyStateType.noResults => Icons.search_off_rounded,
        EmptyStateType.error => Icons.error_outline_rounded,
        EmptyStateType.offline => Icons.wifi_off_rounded,
        EmptyStateType.emptyCart => Icons.shopping_cart_outlined,
      };

  String get _defaultTitle => switch (type) {
        EmptyStateType.noResults => 'No medicines found',
        EmptyStateType.error => 'Failed to load medicines',
        EmptyStateType.offline => 'You\'re offline',
        EmptyStateType.emptyCart => 'Your cart is empty',
      };

  String get _defaultSubtitle => switch (type) {
        EmptyStateType.noResults =>
          'We couldn\'t find any results matching your search criteria. Try different keywords or filters.',
        EmptyStateType.error =>
          'Something went wrong on our end. Please check your connection and try again.',
        EmptyStateType.offline =>
          'No internet connection and no cached data available.',
        EmptyStateType.emptyCart =>
          'Add medicines and health products to your cart to see them here.',
      };

  String get _defaultActionLabel => switch (type) {
        EmptyStateType.noResults => 'Browse All Products',
        EmptyStateType.error => 'Retry',
        EmptyStateType.offline => 'Retry',
        EmptyStateType.emptyCart => 'Browse Products',
      };
}
