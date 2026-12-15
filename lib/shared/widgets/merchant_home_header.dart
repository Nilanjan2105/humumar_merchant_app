import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../features/merchant/domain/merchant_models.dart';
import '../../features/merchant/presentation/providers/merchant_provider.dart';

/// Shared top header for Orders, Dashboard, and Catalogue tabs:
/// - "Welcome Back!" (or store address subtitle) + live `shopName`
/// - Notification bell with unread badge opening Merchant Alerts sheet
/// - Optional interactive Store Open / Closed strip synced with `merchantAccountProvider`
class MerchantHomeHeader extends ConsumerWidget {
  const MerchantHomeHeader({
    super.key,
    this.subtitle,
    this.showStoreStatusBar = false,
  });

  final String? subtitle;
  final bool showStoreStatusBar;

  void _showNotificationsSheet(
    BuildContext context,
    MerchantAccountState account,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Store Alerts & Notifications',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.primaryFixed.withValues(alpha: 0.35),
                borderRadius: AppDimensions.roundedMd,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'New Order Incoming',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Order #HM-2026-1048 from Ananya Sen is waiting for store confirmation.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.pendingAmberBg.withValues(alpha: 0.65),
                borderRadius: AppDimensions.roundedMd,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.inventory_outlined,
                    color: AppColors.pendingAmberText,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Low Stock Reminder',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${account.shop.shopName} has items running low on inventory.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(merchantAccountProvider);
    final notifier = ref.read(merchantAccountProvider.notifier);
    final topPadding = MediaQuery.of(context).padding.top;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          color: AppColors.surfaceContainerLowest,
          padding: EdgeInsets.fromLTRB(16, topPadding + 12, 14, 12),
          child: Row(
            children: [
              // Humumar mini brand pill
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: AppDimensions.roundedMd,
                ),
                child: const Center(
                  child: Icon(
                    Icons.storefront_rounded,
                    color: AppColors.secondary,
                    size: 21,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subtitle ?? 'Welcome Back!',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            account.shop.shopName,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.emeraldTint,
                            borderRadius: AppDimensions.roundedFull,
                          ),
                          child: Text(
                            account.shop.shopCategory.label,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppColors.emeraldGreen,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () {
                  notifier.clearUnreadAlerts();
                  _showNotificationsSheet(context, account);
                },
                borderRadius: AppDimensions.roundedFull,
                child: Padding(
                  padding: const EdgeInsets.all(6),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.textPrimary,
                        size: 25,
                      ),
                      if (account.unreadAlerts > 0)
                        Positioned(
                          right: -1,
                          top: -1,
                          child: Container(
                            width: 15,
                            height: 15,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                '${account.unreadAlerts}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showStoreStatusBar)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: account.shop.isOpen
                  ? AppColors.emeraldGreen
                  : AppColors.inverseSurface,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  account.shop.isOpen
                      ? Icons.store_mall_directory_rounded
                      : Icons.lock_clock_outlined,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    account.shop.isOpen
                        ? 'Store Open • Accepting Orders'
                        : 'Store Closed • Orders Paused',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 28,
                  child: Switch(
                    value: account.shop.isOpen,
                    activeThumbColor: AppColors.emeraldGreen,
                    activeTrackColor: Colors.white,
                    inactiveThumbColor: AppColors.textSecondary,
                    inactiveTrackColor: Colors.white70,
                    onChanged: (_) {
                      notifier.toggleStoreOpen();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            !account.shop.isOpen
                                ? '${account.shop.shopName} is now Open'
                                : '${account.shop.shopName} is marked Closed',
                          ),
                          backgroundColor: !account.shop.isOpen
                              ? AppColors.emeraldGreen
                              : AppColors.inverseSurface,
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          )
        else
          const Divider(height: 1),
      ],
    );
  }
}
