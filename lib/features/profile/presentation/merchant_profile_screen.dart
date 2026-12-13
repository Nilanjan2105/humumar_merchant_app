import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../auth/presentation/widgets/merchant_store_illustration.dart';
import '../../merchant/domain/merchant_models.dart';
import '../../merchant/presentation/providers/merchant_provider.dart';

class MerchantProfileScreen extends ConsumerWidget {
  const MerchantProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(merchantAccountProvider);
    final notifier = ref.read(merchantAccountProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Crimson Top App Bar
          _ProfileTopBar(
            unreadAlerts: account.unreadAlerts,
            onNotificationTap: () {
              notifier.clearUnreadAlerts();
              _showNotificationsSheet(context, account);
            },
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Merchant Profile Card
                  _MerchantIdentityCard(
                    user: account.user,
                    onEditProfile: () =>
                        _showEditPersonalSheet(context, ref, account.user),
                  ),

                  const SizedBox(height: 18),

                  // Store Information Section
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.margin,
                    ),
                    child: Text(
                      'Store Information',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.margin,
                    ),
                    child: _StoreInfoCard(
                      shop: account.shop,
                      address: account.address,
                      onTap: () =>
                          _showEditShopSheet(context, ref, account.shop),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Store Status Availability Card
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.margin,
                    ),
                    child: _StoreStatusCard(
                      isOpen: account.shop.isOpen,
                      onToggle: () {
                        notifier.toggleStoreOpen();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              !account.shop.isOpen
                                  ? '${account.shop.shopName} is now Open for orders'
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

                  const SizedBox(height: 12),

                  // Primary Management Card Group
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.margin,
                    ),
                    child: _CardGroup(
                      children: [
                        _ProfileMenuRow(
                          icon: Icons.person_outline_rounded,
                          title: 'Personal Details',
                          onTap: () => _showEditPersonalSheet(
                            context,
                            ref,
                            account.user,
                          ),
                        ),
                        const Divider(height: 1, indent: 52),
                        _ProfileMenuRow(
                          icon: Icons.storefront_outlined,
                          title: 'Shop Details',
                          onTap: () =>
                              _showEditShopSheet(context, ref, account.shop),
                        ),
                        const Divider(height: 1, indent: 52),
                        _ProfileMenuRow(
                          icon: Icons.location_on_outlined,
                          title: 'Manage Address',
                          onTap: () => _showManageAddressSheet(
                            context,
                            ref,
                            account.address,
                          ),
                        ),
                        const Divider(height: 1, indent: 52),
                        _ProfileMenuRow(
                          icon: Icons.verified_user_outlined,
                          title: 'Verification Status',
                          trailing: _VerificationBadge(
                            status: account.verificationStatus,
                          ),
                          onTap: () => _showVerificationSheet(context, account),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Secondary Settings & Support Card Group
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.margin,
                    ),
                    child: _CardGroup(
                      children: [
                        _ProfileMenuRow(
                          icon: Icons.settings_outlined,
                          title: 'Account Settings',
                          onTap: () =>
                              _showAccountSettingsSheet(context, ref, account),
                        ),
                        const Divider(height: 1, indent: 52),
                        _ProfileMenuRow(
                          icon: Icons.help_outline_rounded,
                          title: 'Help & Support',
                          onTap: () => _showHelpSupportSheet(context),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Logout Card
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.margin,
                    ),
                    child: _CardGroup(
                      children: [
                        InkWell(
                          onTap: () => _confirmLogout(context, ref),
                          borderRadius: AppDimensions.roundedLg,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 15,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.logout_rounded,
                                  color: AppColors.primary,
                                  size: 22,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    'Logout',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.roundedLg,
          side: const BorderSide(color: AppColors.borderLight),
        ),
        title: const Text('Logout from Humumar?'),
        content: const Text(
          'You will be signed out of your merchant session on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogCtx).pop();
              ref.read(merchantAccountProvider.notifier).logout();
              context.go('/login');
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(100, 42),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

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
              'Merchant Alerts',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.pendingAmberBg.withValues(alpha: 0.6),
                borderRadius: AppDimensions.roundedMd,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.pendingAmberText,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verification ${account.verificationStatus.label}',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Your store "${account.shop.shopName}" is queued for admin review. You can edit shop and address details anytime.',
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

  void _showEditPersonalSheet(
    BuildContext context,
    WidgetRef ref,
    MerchantUser user,
  ) {
    final nameCtrl = TextEditingController(text: user.fullname);
    final emailCtrl = TextEditingController(text: user.email);
    final mobileCtrl = TextEditingController(text: user.mobile);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Personal Details',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  Wrap(
                    spacing: 6,
                    children: [
                      _MiniStatusPill(
                        label: user.active ? 'Active' : 'Inactive',
                        isSuccess: user.active,
                      ),
                      _MiniStatusPill(
                        label: user.emailVerifiedStatus
                            ? 'Email Verified'
                            : 'Unverified',
                        isSuccess: user.emailVerifiedStatus,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: mobileCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Mobile Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  ref
                      .read(merchantAccountProvider.notifier)
                      .updatePersonalDetails(
                        fullname: nameCtrl.text,
                        email: emailCtrl.text,
                        mobile: mobileCtrl.text,
                      );
                  Navigator.of(sheetCtx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Personal details updated'),
                      backgroundColor: AppColors.emeraldGreen,
                    ),
                  );
                },
                child: const Text('Save Personal Details'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditShopSheet(
    BuildContext context,
    WidgetRef ref,
    MerchantShop shop,
  ) {
    final shopNameCtrl = TextEditingController(text: shop.shopName);
    final descCtrl = TextEditingController(text: shop.shopDescription);
    final openTimeCtrl = TextEditingController(text: shop.openingTime);
    final closeTimeCtrl = TextEditingController(text: shop.closingTime);
    var selectedCategory = shop.shopCategory;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Shop Details',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: shopNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Shop Name',
                    prefixIcon: Icon(Icons.storefront_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Shop Category',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: ShopCategory.values.map((cat) {
                    final isSelected = selectedCategory == cat;
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          right: cat == ShopCategory.grocery ? 8 : 0,
                        ),
                        child: ChoiceChip(
                          label: Text(cat.label),
                          selected: isSelected,
                          selectedColor: AppColors.emeraldTint,
                          onSelected: (_) =>
                              setSheetState(() => selectedCategory = cat),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Shop Description',
                    prefixIcon: Icon(Icons.description_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: openTimeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Opening Time',
                          prefixIcon: Icon(Icons.schedule_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: closeTimeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Closing Time',
                          prefixIcon: Icon(Icons.schedule_outlined),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () {
                    ref
                        .read(merchantAccountProvider.notifier)
                        .updateShopDetails(
                          shopName: shopNameCtrl.text,
                          shopCategory: selectedCategory,
                          shopDescription: descCtrl.text,
                          openingTime: openTimeCtrl.text,
                          closingTime: closeTimeCtrl.text,
                        );
                    Navigator.of(sheetCtx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Shop details updated'),
                        backgroundColor: AppColors.emeraldGreen,
                      ),
                    );
                  },
                  child: const Text('Save Shop Details'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showManageAddressSheet(
    BuildContext context,
    WidgetRef ref,
    MerchantAddress address,
  ) {
    final stateCtrl = TextEditingController(text: address.state);
    final districtCtrl = TextEditingController(text: address.district);
    final cityCtrl = TextEditingController(text: address.city);
    final localityCtrl = TextEditingController(text: address.locality);
    final pincodeCtrl = TextEditingController(text: address.pincode);
    final landmarkCtrl = TextEditingController(text: address.landmark);
    final digipinCtrl = TextEditingController(text: address.digipin);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Manage Shop Address',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                'Zone #${address.zoneId} • ${address.latitude.toStringAsFixed(4)}, ${address.longitude.toStringAsFixed(4)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: stateCtrl,
                      decoration: const InputDecoration(labelText: 'State'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: districtCtrl,
                      decoration: const InputDecoration(labelText: 'District'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: cityCtrl,
                      decoration: const InputDecoration(labelText: 'City'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: pincodeCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'PIN Code'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: localityCtrl,
                decoration: const InputDecoration(labelText: 'Locality'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: landmarkCtrl,
                      decoration: const InputDecoration(labelText: 'Landmark'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: digipinCtrl,
                      decoration: const InputDecoration(labelText: 'DIGIPIN'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: () {
                  ref
                      .read(merchantAccountProvider.notifier)
                      .updateAddressDetails(
                        stateName: stateCtrl.text,
                        district: districtCtrl.text,
                        city: cityCtrl.text,
                        locality: localityCtrl.text,
                        pincode: pincodeCtrl.text,
                        digipin: digipinCtrl.text,
                        landmark: landmarkCtrl.text,
                        latitude: address.latitude,
                        longitude: address.longitude,
                      );
                  Navigator.of(sheetCtx).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Store address updated'),
                      backgroundColor: AppColors.emeraldGreen,
                    ),
                  );
                },
                child: const Text('Update Address'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showVerificationSheet(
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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Verification Status',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                _VerificationBadge(status: account.verificationStatus),
              ],
            ),
            const SizedBox(height: 12),
            const _ChecklistItem(
              label: 'Personal Details (merchant_user)',
              done: true,
            ),
            const _ChecklistItem(
              label: 'Shop Registration (shop)',
              done: true,
            ),
            const _ChecklistItem(
              label: 'Address & Delivery Zone Mapping (address)',
              done: true,
            ),
            _ChecklistItem(
              label: 'Email / Mobile Contact Verification',
              done: account.user.emailVerifiedStatus,
            ),
            _ChecklistItem(
              label: 'Admin Verification Approval',
              done: account.verificationStatus == VerificationStatus.verified,
            ),
          ],
        ),
      ),
    );
  }

  void _showAccountSettingsSheet(
    BuildContext context,
    WidgetRef ref,
    MerchantAccountState account,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => Consumer(
        builder: (ctx, modalRef, _) {
          final live = modalRef.watch(merchantAccountProvider);
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Account Settings',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 14),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppColors.emeraldGreen,
                  title: const Text('Order Notifications'),
                  subtitle:
                      const Text('Instant sound & alerts for incoming orders'),
                  value: live.orderNotifications,
                  onChanged: (val) => modalRef
                      .read(merchantAccountProvider.notifier)
                      .updateNotifications(orders: val),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeTrackColor: AppColors.primary,
                  title: const Text('Promotional Updates'),
                  subtitle:
                      const Text('Platform offers & merchant growth tips'),
                  value: live.promoNotifications,
                  onChanged: (val) => modalRef
                      .read(merchantAccountProvider.notifier)
                      .updateNotifications(promos: val),
                ),
                const Divider(height: 20),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.lock_reset_outlined),
                  title: const Text('Change Password'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content:
                            Text('Password change link sent to your email'),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showHelpSupportSheet(BuildContext context) {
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
              'Help & Support',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: AppColors.primaryFixed,
                child: Icon(Icons.support_agent_rounded, color: AppColors.primary),
              ),
              title: const Text('Merchant Partner Desk'),
              subtitle: const Text('partners@humumar.in • +91 1800 120 4422'),
              onTap: () => Navigator.of(ctx).pop(),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const CircleAvatar(
                backgroundColor: AppColors.emeraldTint,
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: AppColors.emeraldGreen,
                ),
              ),
              title: const Text('Live Onboarding Support'),
              subtitle: const Text('Typical response time: under 5 minutes'),
              onTap: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileTopBar extends StatelessWidget {
  const _ProfileTopBar({
    required this.unreadAlerts,
    required this.onNotificationTap,
  });

  final int unreadAlerts;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    return Container(
      width: double.infinity,
      color: AppColors.primary,
      padding: EdgeInsets.fromLTRB(20, topPadding + 14, 16, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Merchant Profile',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
          ),
          InkWell(
            onTap: onNotificationTap,
            borderRadius: AppDimensions.roundedFull,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                if (unreadAlerts > 0)
                  Positioned(
                    right: 2,
                    top: 1,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary,
                          width: 1.5,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '$unreadAlerts',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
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
        ],
      ),
    );
  }
}

class _MerchantIdentityCard extends StatelessWidget {
  const _MerchantIdentityCard({
    required this.user,
    required this.onEditProfile,
  });

  final MerchantUser user;
  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        border: Border(
          bottom: BorderSide(color: AppColors.borderLight),
        ),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Circular Avatar with Edit Badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  color: AppColors.primaryFixed,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    user.initials,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                  child: const Icon(
                    Icons.edit_rounded,
                    size: 11,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 12),

          // Name, Email, Mobile
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullname,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.mail_outline_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        user.email,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.phone_outlined,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        user.mobile,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textPrimary,
                            ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Edit Profile Pill Button
          OutlinedButton.icon(
            onPressed: onEditProfile,
            icon: const Icon(Icons.edit_outlined, size: 14),
            label: const Text('Edit Profile'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: const BorderSide(color: AppColors.primary, width: 1.2),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: const Size(0, 32),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: AppDimensions.roundedFull,
              ),
              textStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoreInfoCard extends StatelessWidget {
  const _StoreInfoCard({
    required this.shop,
    required this.address,
    required this.onTap,
  });

  final MerchantShop shop;
  final MerchantAddress address;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: AppDimensions.roundedLg,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Storefront Thumbnail
              Container(
                width: 68,
                height: 62,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5EB),
                  borderRadius: AppDimensions.roundedMd,
                  border: Border.all(color: AppColors.borderLight),
                ),
                padding: const EdgeInsets.all(4),
                child: const MerchantStoreIllustration(compact: true),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shop.shopName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldTint,
                        borderRadius: AppDimensions.roundedSm,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            shop.shopCategory == ShopCategory.grocery
                                ? Icons.shopping_cart_outlined
                                : Icons.checkroom_outlined,
                            size: 13,
                            color: AppColors.emeraldGreen,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            shop.shopCategory.label,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: AppColors.emeraldGreen,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            address.formattedSummary,
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StoreStatusCard extends StatelessWidget {
  const _StoreStatusCard({
    required this.isOpen,
    required this.onToggle,
  });

  final bool isOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: InkWell(
        onTap: onToggle,
        borderRadius: AppDimensions.roundedLg,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              const Icon(
                Icons.storefront_outlined,
                color: AppColors.textPrimary,
                size: 22,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  'Store Status',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: isOpen
                      ? AppColors.emeraldTint
                      : AppColors.errorContainer,
                  borderRadius: AppDimensions.roundedFull,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isOpen
                            ? AppColors.emeraldGreen
                            : AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isOpen ? 'Open' : 'Closed',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: isOpen
                                ? AppColors.emeraldGreen
                                : AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardGroup extends StatelessWidget {
  const _CardGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: Column(children: children),
    );
  }
}

class _ProfileMenuRow extends StatelessWidget {
  const _ProfileMenuRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textPrimary, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
              ),
            ),
            if (trailing != null) ...[
              trailing!,
              const SizedBox(width: 6),
            ],
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _VerificationBadge extends StatelessWidget {
  const _VerificationBadge({required this.status});

  final VerificationStatus status;

  @override
  Widget build(BuildContext context) {
    final isVerified = status == VerificationStatus.verified;
    final isRejected = status == VerificationStatus.rejected;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isVerified
            ? AppColors.emeraldTint
            : isRejected
                ? AppColors.errorContainer
                : AppColors.pendingAmberBg,
        borderRadius: AppDimensions.roundedFull,
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: isVerified
                  ? AppColors.emeraldGreen
                  : isRejected
                      ? AppColors.error
                      : AppColors.pendingAmberText,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _MiniStatusPill extends StatelessWidget {
  const _MiniStatusPill({required this.label, required this.isSuccess});

  final String label;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isSuccess ? AppColors.emeraldTint : AppColors.pendingAmberBg,
        borderRadius: AppDimensions.roundedFull,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isSuccess
                  ? AppColors.emeraldGreen
                  : AppColors.pendingAmberText,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _ChecklistItem extends StatelessWidget {
  const _ChecklistItem({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle_rounded : Icons.schedule_rounded,
            size: 20,
            color: done ? AppColors.emeraldGreen : AppColors.pendingAmberText,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
