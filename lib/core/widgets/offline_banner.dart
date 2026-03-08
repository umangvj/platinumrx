import 'package:flutter/material.dart';
import 'package:platinumrx/core/theme/app_theme.dart';
import 'package:platinumrx/core/utils/date_utils.dart';

class OfflineBanner extends StatelessWidget {
  final DateTime? lastSyncAt;
  final VoidCallback? onRefresh;

  const OfflineBanner({super.key, this.lastSyncAt, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final lastUpdated =
        lastSyncAt != null ? AppDateUtils.timeAgo(lastSyncAt!) : 'unknown';

    return Container(
      width: double.infinity,
      color: AppColors.primaryLight,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.wifi_off_rounded, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Offline mode',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  'Showing cached medicines · Updated $lastUpdated',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          if (onRefresh != null)
            TextButton(
              onPressed: onRefresh,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Refresh',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}
