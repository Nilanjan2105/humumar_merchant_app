import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/merchant_home_header.dart';
import '../domain/order_models.dart';
import 'providers/orders_provider.dart';

class OrdersScreen extends ConsumerWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersState = ref.watch(ordersProvider);
    final notifier = ref.read(ordersProvider.notifier);
    final filteredOrders = ordersState.filteredOrders;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const MerchantHomeHeader(showStoreStatusBar: true),

          // Horizontal Status Filter Chips
          Container(
            color: AppColors.surfaceContainerLowest,
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  _OrderStatusChip(
                    label: 'All',
                    count: ordersState.countForStatus(null),
                    isSelected: ordersState.selectedStatusFilter == null,
                    onTap: () => notifier.selectStatusFilter(null),
                  ),
                  const SizedBox(width: 8),
                  for (final status in MerchantOrderStatus.values) ...[
                    _OrderStatusChip(
                      label: status.label,
                      count: ordersState.countForStatus(status),
                      isSelected: ordersState.selectedStatusFilter == status,
                      onTap: () => notifier.selectStatusFilter(status),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),

          // Bluetooth Printer + Export + Filter Toolbar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: AppDimensions.roundedMd,
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.print_outlined,
                          size: 20,
                          color: ordersState.bluetoothPrinterConnected
                              ? AppColors.emeraldGreen
                              : AppColors.textPrimary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Bluetooth Printer',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(fontWeight: FontWeight.w600),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Switch(
                          value: ordersState.bluetoothPrinterConnected,
                          activeThumbColor: Colors.white,
                          activeTrackColor: AppColors.emeraldGreen,
                          onChanged: (_) {
                            notifier.toggleBluetoothPrinter();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  !ordersState.bluetoothPrinterConnected
                                      ? 'Thermal Bluetooth printer paired'
                                      : 'Bluetooth printer disconnected',
                                ),
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _ToolbarSquareButton(
                  icon: Icons.ios_share_outlined,
                  tooltip: 'Export Orders',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Exported ${filteredOrders.length} orders summary',
                        ),
                        backgroundColor: AppColors.emeraldGreen,
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                _ToolbarSquareButton(
                  icon: Icons.filter_alt_outlined,
                  tooltip: 'Filter Orders',
                  showActiveDot: ordersState.filterCriteria.hasActiveFilters,
                  onTap: () => _showOrderFilterSheet(context, ref, ordersState),
                ),
              ],
            ),
          ),

          // Orders Feed or Empty State
          Expanded(
            child: filteredOrders.isEmpty
                ? _EmptyOrdersState(
                    hasFilters: ordersState.selectedStatusFilter != null ||
                        ordersState.filterCriteria.hasActiveFilters,
                    onReset: () {
                      notifier.selectStatusFilter(null);
                      notifier.clearFilters();
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: filteredOrders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final order = filteredOrders[index];
                      return _OrderCard(
                        order: order,
                        onTap: () => _showOrderDetailsSheet(context, ref, order),
                        onStatusAction: (nextStatus) {
                          notifier.updateOrderStatus(order.id, nextStatus);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '${order.invoiceId} moved to ${nextStatus.label}',
                              ),
                              backgroundColor:
                                  nextStatus == MerchantOrderStatus.cancelled
                                      ? AppColors.error
                                      : AppColors.emeraldGreen,
                              duration: const Duration(seconds: 1),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showOrderFilterSheet(
    BuildContext context,
    WidgetRef ref,
    OrdersState currentState,
  ) {
    var draft = currentState.filterCriteria;
    var activePane = 0;
    final customerCtrl = TextEditingController(text: draft.customerQuery);

    const panes = [
      'Order Time',
      'Delivery Mode',
      'Payment Status',
      'Customer / Invoice',
    ];

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return SafeArea(
            child: SizedBox(
              height: MediaQuery.of(ctx).size.height * 0.62,
              child: Column(
                children: [
                  // Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 12, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filter Your Search',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18,
                                  ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.of(sheetCtx).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),

                  // 2-Pane Split Body (inspired by reference filter modal)
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 136,
                          color: AppColors.surfaceContainerLow,
                          child: ListView.builder(
                            itemCount: panes.length,
                            itemBuilder: (_, i) {
                              final selected = activePane == i;
                              return InkWell(
                                onTap: () => setSheetState(() => activePane = i),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? AppColors.surfaceContainerLowest
                                        : Colors.transparent,
                                    border: Border(
                                      left: BorderSide(
                                        color: selected
                                            ? AppColors.primary
                                            : Colors.transparent,
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    panes[i],
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: selected
                                              ? AppColors.primary
                                              : AppColors.textSecondary,
                                        ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (activePane == 0) ...[
                                  for (final opt in [
                                    'All Time',
                                    'Today',
                                    'Last 7 Days',
                                  ])
                                    RadioListTile<String>(
                                      contentPadding: EdgeInsets.zero,
                                      activeColor: AppColors.primary,
                                      title: Text(opt),
                                      value: opt,
                                      groupValue: draft.orderTime,
                                      onChanged: (v) => setSheetState(
                                        () => draft =
                                            draft.copyWith(orderTime: v),
                                      ),
                                    ),
                                ] else if (activePane == 1) ...[
                                  RadioListTile<OrderDeliveryMode?>(
                                    contentPadding: EdgeInsets.zero,
                                    activeColor: AppColors.primary,
                                    title: const Text('All Modes'),
                                    value: null,
                                    groupValue: draft.deliveryMode,
                                    onChanged: (_) => setSheetState(
                                      () => draft = draft.copyWith(
                                        clearDeliveryMode: true,
                                      ),
                                    ),
                                  ),
                                  for (final mode in OrderDeliveryMode.values)
                                    RadioListTile<OrderDeliveryMode?>(
                                      contentPadding: EdgeInsets.zero,
                                      activeColor: AppColors.primary,
                                      title: Text(mode.label),
                                      value: mode,
                                      groupValue: draft.deliveryMode,
                                      onChanged: (v) => setSheetState(
                                        () => draft =
                                            draft.copyWith(deliveryMode: v),
                                      ),
                                    ),
                                ] else if (activePane == 2) ...[
                                  for (final p in [
                                    'All',
                                    'Paid Only',
                                    'Unpaid',
                                  ])
                                    RadioListTile<String>(
                                      contentPadding: EdgeInsets.zero,
                                      activeColor: AppColors.primary,
                                      title: Text(p),
                                      value: p,
                                      groupValue: draft.paymentFilter,
                                      onChanged: (v) => setSheetState(
                                        () => draft =
                                            draft.copyWith(paymentFilter: v),
                                      ),
                                    ),
                                ] else ...[
                                  TextField(
                                    controller: customerCtrl,
                                    decoration: const InputDecoration(
                                      labelText: 'Customer or Invoice ID',
                                      hintText: 'e.g. Ananya or HM-2026',
                                      prefixIcon: Icon(Icons.search_rounded),
                                    ),
                                    onChanged: (val) => draft =
                                        draft.copyWith(customerQuery: val),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Divider(height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    child: Row(
                      children: [
                        TextButton(
                          onPressed: () {
                            ref.read(ordersProvider.notifier).clearFilters();
                            Navigator.of(sheetCtx).pop();
                          },
                          child: Text(
                            'Clear Filters',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(color: AppColors.textPrimary),
                          ),
                        ),
                        const Spacer(),
                        SizedBox(
                          width: 130,
                          height: 44,
                          child: ElevatedButton(
                            onPressed: () {
                              ref
                                  .read(ordersProvider.notifier)
                                  .updateFilterCriteria(
                                    draft.copyWith(
                                      customerQuery: customerCtrl.text,
                                    ),
                                  );
                              Navigator.of(sheetCtx).pop();
                            },
                            child: const Text('Apply'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showOrderDetailsSheet(
    BuildContext context,
    WidgetRef ref,
    MerchantOrder order,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceContainerLowest,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.9,
        builder: (_, scrollCtrl) => ListView(
          controller: scrollCtrl,
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '#${order.invoiceId}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      '${order.deliveryMode.label} • ${order.isPaid ? "Paid Online" : "Cash on Delivery"}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                _StatusBadgePill(status: order.status),
              ],
            ),
            const SizedBox(height: 16),

            // Customer & Delivery Info Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: AppDimensions.roundedMd,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        order.customerName,
                        style: Theme.of(context)
                            .textTheme
                            .labelLarge
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      Text(
                        order.customerPhone,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.deliveryLocality,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                  if (order.deliveryPartnerName != null) ...[
                    const Divider(height: 16),
                    Row(
                      children: [
                        const Icon(
                          Icons.delivery_dining_outlined,
                          size: 18,
                          color: AppColors.emeraldGreen,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Rider: ${order.deliveryPartnerName}${order.timeToArriveMinutes != null ? " (${order.timeToArriveMinutes} min away)" : ""}',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.secondaryFixed,
                            borderRadius: AppDimensions.roundedSm,
                          ),
                          child: Text(
                            'OTP ${order.deliveryVerificationOtp}',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: AppColors.onSecondaryFixed,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),
            Text(
              'Ordered Items (${order.totalItemCount})',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),

            Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: AppDimensions.roundedMd,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                children: [
                  for (int i = 0; i < order.items.length; i++) ...[
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.primaryFixed
                                  .withValues(alpha: 0.45),
                              borderRadius: AppDimensions.roundedSm,
                            ),
                            child: Center(
                              child: Text(
                                '${order.items[i].quantity}×',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w800,
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  order.items[i].itemName,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                Text(
                                  '${order.items[i].unitLabel} • ₹${order.items[i].unitPrice.toStringAsFixed(0)} each',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${order.items[i].lineTotal.toStringAsFixed(0)}',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    if (i < order.items.length - 1) const Divider(height: 1),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Bill Summary
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: AppDimensions.roundedMd,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Column(
                children: [
                  _BillRow(
                    label: 'Item Total',
                    value: '₹${order.totalPrice.toStringAsFixed(2)}',
                  ),
                  const SizedBox(height: 6),
                  _BillRow(
                    label: 'Store Discount',
                    value: '-₹${order.discount.toStringAsFixed(2)}',
                    valueColor: AppColors.emeraldGreen,
                  ),
                  const Divider(height: 16),
                  _BillRow(
                    label: 'Payable Total',
                    value: '₹${order.discountedPrice.toStringAsFixed(2)}',
                    isBold: true,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () {
                Navigator.of(sheetCtx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Receipt printed for #${order.invoiceId}'),
                    backgroundColor: AppColors.emeraldGreen,
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              icon: const Icon(Icons.print_outlined),
              label: const Text('Print KOT / Invoice'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderStatusChip extends StatelessWidget {
  const _OrderStatusChip({
    required this.label,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.roundedFull,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : AppColors.surfaceContainerLowest,
          borderRadius: AppDimensions.roundedFull,
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.borderLight,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.22)
                    : AppColors.surfaceContainerLow,
                borderRadius: AppDimensions.roundedFull,
              ),
              child: Text(
                '$count',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color:
                          isSelected ? Colors.white : AppColors.textSecondary,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolbarSquareButton extends StatelessWidget {
  const _ToolbarSquareButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.showActiveDot = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool showActiveDot;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppDimensions.roundedMd,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: AppDimensions.roundedMd,
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 21, color: AppColors.textPrimary),
              if (showActiveDot)
                Positioned(
                  right: 9,
                  top: 9,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onTap,
    required this.onStatusAction,
  });

  final MerchantOrder order;
  final VoidCallback onTap;
  final ValueChanged<MerchantOrderStatus> onStatusAction;

  String _relativeTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    return '${diff.inHours}h ago';
  }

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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row: Invoice ID + time + Status badge
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            '#${order.invoiceId}',
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '• ${_relativeTime(order.createdAt)}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _StatusBadgePill(status: order.status),
                ],
              ),
              const SizedBox(height: 8),

              // Customer & Locality
              Row(
                children: [
                  const Icon(
                    Icons.person_outline_rounded,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${order.customerName} • ${order.deliveryLocality}',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Line items summary
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLow,
                  borderRadius: AppDimensions.roundedDefault,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final line in order.items.take(2))
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Text(
                              '${line.quantity}× ',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            Expanded(
                              child: Text(
                                '${line.itemName} (${line.unitLabel})',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '₹${line.lineTotal.toStringAsFixed(0)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    if (order.items.length > 2)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          '+${order.items.length - 2} more item(s)',
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(color: AppColors.tertiary),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Total, Payment, and Delivery OTP
              Row(
                children: [
                  Text(
                    '₹${order.discountedPrice.toStringAsFixed(0)}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: order.isPaid
                          ? AppColors.emeraldTint
                          : AppColors.pendingAmberBg,
                      borderRadius: AppDimensions.roundedSm,
                    ),
                    child: Text(
                      order.isPaid ? 'PAID' : 'COD',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: order.isPaid
                                ? AppColors.emeraldGreen
                                : AppColors.pendingAmberText,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    'OTP: ${order.deliveryVerificationOtp}',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ],
              ),

              // Merchant Action Buttons
              if (order.status == MerchantOrderStatus.newOrder) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            onStatusAction(MerchantOrderStatus.cancelled),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          minimumSize: const Size(0, 42),
                        ),
                        child: const Text('Reject'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: () =>
                            onStatusAction(MerchantOrderStatus.pending),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.emeraldGreen,
                          minimumSize: const Size(0, 42),
                        ),
                        child: const Text('Accept Order'),
                      ),
                    ),
                  ],
                ),
              ] else if (order.status == MerchantOrderStatus.pending) ...[
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () =>
                      onStatusAction(MerchantOrderStatus.orderReady),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.tertiary,
                    minimumSize: const Size(0, 42),
                  ),
                  child: const Text('Mark Order Ready'),
                ),
              ] else if (order.status == MerchantOrderStatus.orderReady) ...[
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () =>
                      onStatusAction(MerchantOrderStatus.dispatched),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 42),
                  ),
                  child: const Text('Dispatch to Rider'),
                ),
              ] else if (order.status == MerchantOrderStatus.dispatched) ...[
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () =>
                      onStatusAction(MerchantOrderStatus.completed),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.emeraldGreen,
                    minimumSize: const Size(0, 42),
                  ),
                  child: const Text('Mark Completed'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadgePill extends StatelessWidget {
  const _StatusBadgePill({required this.status});
  final MerchantOrderStatus status;

  @override
  Widget build(BuildContext context) {
    late final Color bg;
    late final Color fg;

    switch (status) {
      case MerchantOrderStatus.newOrder:
        bg = AppColors.primaryFixed;
        fg = AppColors.primary;
      case MerchantOrderStatus.pending:
        bg = AppColors.pendingAmberBg;
        fg = AppColors.pendingAmberText;
      case MerchantOrderStatus.orderReady:
      case MerchantOrderStatus.dispatched:
        bg = AppColors.tertiaryFixed;
        fg = AppColors.tertiary;
      case MerchantOrderStatus.completed:
        bg = AppColors.emeraldTint;
        fg = AppColors.emeraldGreen;
      case MerchantOrderStatus.cancelled:
        bg = AppColors.errorContainer;
        fg = AppColors.error;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppDimensions.roundedFull,
      ),
      child: Text(
        status.label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
              fontSize: 11.5,
            ),
      ),
    );
  }
}

class _EmptyOrdersState extends StatelessWidget {
  const _EmptyOrdersState({
    required this.hasFilters,
    required this.onReset,
  });

  final bool hasFilters;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppColors.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 34,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'No Orders',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              hasFilters
                  ? 'No orders match the active filters.'
                  : 'Incoming customer orders will appear here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            if (hasFilters) ...[
              const SizedBox(height: 14),
              OutlinedButton(
                onPressed: onReset,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(140, 40),
                ),
                child: const Text('Show All Orders'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BillRow extends StatelessWidget {
  const _BillRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isBold = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isBold;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w500,
              ),
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: isBold ? FontWeight.w800 : FontWeight.w700,
                color: valueColor ?? AppColors.textPrimary,
              ),
        ),
      ],
    );
  }
}
