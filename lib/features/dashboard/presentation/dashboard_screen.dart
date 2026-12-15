import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../shared/widgets/merchant_home_header.dart';
import '../../orders/domain/order_models.dart';
import '../../orders/presentation/providers/orders_provider.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  String _selectedPeriod = 'Today';
  bool _showEarningsSegment = false; // false => Orders, true => Earnings
  String _reportYear = '2026';
  String _reportGranularity = 'Month';
  String _payoutFilter = 'All Orders';

  void _openStatusInOrders(MerchantOrderStatus status) {
    ref.read(ordersProvider.notifier).selectStatusFilter(status);
    context.go('/orders');
  }

  @override
  Widget build(BuildContext context) {
    final ordersState = ref.watch(ordersProvider);
    final orders = ordersState.orders;

    final cancelledCount =
        orders.where((o) => o.status == MerchantOrderStatus.cancelled).length;
    final pendingCount = orders
        .where(
          (o) =>
              o.status == MerchantOrderStatus.newOrder ||
              o.status == MerchantOrderStatus.pending ||
              o.status == MerchantOrderStatus.orderReady,
        )
        .length;
    final dispatchedCount =
        orders.where((o) => o.status == MerchantOrderStatus.dispatched).length;
    final completedCount =
        orders.where((o) => o.status == MerchantOrderStatus.completed).length;

    final paidTotal = orders
        .where(
          (o) => o.isPayoutSettled && o.status != MerchantOrderStatus.cancelled,
        )
        .fold<double>(0, (s, o) => s + o.discountedPrice);
    final unpaidTotal = orders
        .where(
          (o) =>
              !o.isPayoutSettled && o.status != MerchantOrderStatus.cancelled,
        )
        .fold<double>(0, (s, o) => s + o.discountedPrice);

    final periodMultiplier = _selectedPeriod == 'Today'
        ? 1.0
        : _selectedPeriod == 'Monthly'
            ? 14.0
            : 22.0;

    final displayPaid = paidTotal * periodMultiplier;
    final displayUnpaid = unpaidTotal * periodMultiplier;
    final totalEarnings = displayPaid + displayUnpaid;
    final commissionAmount = totalEarnings * 0.12;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const MerchantHomeHeader(),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date / Period Selector Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: AppDimensions.roundedLg,
                      border: Border.all(color: AppColors.borderLight),
                      boxShadow: AppDimensions.shadowCard,
                    ),
                    child: Row(
                      children: [
                        PopupMenuButton<String>(
                          initialValue: _selectedPeriod,
                          onSelected: (val) =>
                              setState(() => _selectedPeriod = val),
                          itemBuilder: (_) => const [
                            PopupMenuItem(value: 'Today', child: Text('Today')),
                            PopupMenuItem(
                              value: 'Monthly',
                              child: Text('Monthly'),
                            ),
                            PopupMenuItem(
                              value: 'Date Range',
                              child: Text('Date Range'),
                            ),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLow,
                              borderRadius: AppDimensions.roundedMd,
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _selectedPeriod,
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: 18,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${orders.length} active records',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Segmented Switcher: Earnings | Orders
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: AppDimensions.roundedFull,
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SegmentPillButton(
                            label: 'Earnings',
                            isSelected: _showEarningsSegment,
                            onTap: () =>
                                setState(() => _showEarningsSegment = true),
                          ),
                        ),
                        Expanded(
                          child: _SegmentPillButton(
                            label: 'Orders',
                            isSelected: !_showEarningsSegment,
                            onTap: () =>
                                setState(() => _showEarningsSegment = false),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (!_showEarningsSegment) ...[
                    // Orders 2x2 Summary Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: AppDimensions.roundedLg,
                        border: Border.all(color: AppColors.borderLight),
                        boxShadow: AppDimensions.shadowCard,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Orders Overview',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _SummaryStatTile(
                                  label: 'Cancelled',
                                  count: cancelledCount,
                                  badgeColor: AppColors.primary,
                                  icon: Icons.cancel_outlined,
                                  onTap: () => _openStatusInOrders(
                                    MerchantOrderStatus.cancelled,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SummaryStatTile(
                                  label: 'Pending',
                                  count: pendingCount,
                                  badgeColor: AppColors.secondaryContainer,
                                  icon: Icons.hourglass_bottom_rounded,
                                  onTap: () => _openStatusInOrders(
                                    MerchantOrderStatus.pending,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _SummaryStatTile(
                                  label: 'Dispatched',
                                  count: dispatchedCount,
                                  badgeColor: AppColors.tertiary,
                                  icon: Icons.local_shipping_outlined,
                                  onTap: () => _openStatusInOrders(
                                    MerchantOrderStatus.dispatched,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _SummaryStatTile(
                                  label: 'Completed',
                                  count: completedCount,
                                  badgeColor: AppColors.emeraldGreen,
                                  icon: Icons.check_circle_outline_rounded,
                                  onTap: () => _openStatusInOrders(
                                    MerchantOrderStatus.completed,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Revenue & Commission Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: AppDimensions.roundedLg,
                        border: Border.all(color: AppColors.borderLight),
                        boxShadow: AppDimensions.shadowCard,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Revenue & Commission',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLow,
                              borderRadius: AppDimensions.roundedMd,
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: AppColors.tertiaryFixed,
                                    borderRadius: AppDimensions.roundedDefault,
                                  ),
                                  child: const Icon(
                                    Icons.calendar_month_outlined,
                                    color: AppColors.tertiary,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$_selectedPeriod Platform Commission (12%)',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '₹${commissionAmount.toStringAsFixed(2)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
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

                    const SizedBox(height: 14),

                    // Order Report Chart Card
                    _OrderReportCard(
                      year: _reportYear,
                      granularity: _reportGranularity,
                      onYearChanged: (y) => setState(() => _reportYear = y),
                      onGranularityChanged: (g) =>
                          setState(() => _reportGranularity = g),
                    ),
                  ] else ...[
                    // Earnings Segment View
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: AppDimensions.roundedLg,
                        border: Border.all(color: AppColors.borderLight),
                        boxShadow: AppDimensions.shadowCard,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: AppColors.emeraldTint,
                                  borderRadius: AppDimensions.roundedDefault,
                                ),
                                child: const Icon(
                                  Icons.account_balance_wallet_outlined,
                                  color: AppColors.emeraldGreen,
                                  size: 19,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                'Total Earning',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '₹${totalEarnings.toStringAsFixed(2)}',
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.emeraldTint,
                                    borderRadius: AppDimensions.roundedMd,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            size: 15,
                                            color: AppColors.emeraldGreen,
                                          ),
                                          const SizedBox(width: 5),
                                          Flexible(
                                            child: Text(
                                              'Paid Earnings',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: AppColors.textPrimary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '₹${displayPaid.toStringAsFixed(2)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryFixed
                                        .withValues(alpha: 0.45),
                                    borderRadius: AppDimensions.roundedMd,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(
                                            Icons.hourglass_top_rounded,
                                            size: 15,
                                            color: AppColors.primary,
                                          ),
                                          const SizedBox(width: 5),
                                          Flexible(
                                            child: Text(
                                              'Unpaid Earnings',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .bodySmall
                                                  ?.copyWith(
                                                    color: AppColors.textPrimary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        '₹${displayUnpaid.toStringAsFixed(2)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Past Payout Cycle List Card
                    _PayoutCycleCard(
                      orders: orders,
                      selectedFilter: _payoutFilter,
                      onFilterChanged: (val) =>
                          setState(() => _payoutFilter = val),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentPillButton extends StatelessWidget {
  const _SegmentPillButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.roundedFull,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primary
              : Colors.transparent,
          borderRadius: AppDimensions.roundedFull,
        ),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ),
      ),
    );
  }
}

class _SummaryStatTile extends StatelessWidget {
  const _SummaryStatTile({
    required this.label,
    required this.count,
    required this.badgeColor,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final int count;
  final Color badgeColor;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: AppDimensions.roundedMd,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: AppDimensions.roundedMd,
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$count',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ],
            ),
          ),
          Positioned(
            right: -4,
            top: -4,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(icon, size: 14, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderReportCard extends StatelessWidget {
  const _OrderReportCard({
    required this.year,
    required this.granularity,
    required this.onYearChanged,
    required this.onGranularityChanged,
  });

  final String year;
  final String granularity;
  final ValueChanged<String> onYearChanged;
  final ValueChanged<String> onGranularityChanged;

  @override
  Widget build(BuildContext context) {
    final values = year == '2026'
        ? const [12.0, 18.0, 15.0, 26.0, 31.0, 38.0]
        : const [8.0, 11.0, 14.0, 16.0, 21.0, 24.0];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Order Report',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              PopupMenuButton<String>(
                initialValue: year,
                onSelected: onYearChanged,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: '2026', child: Text('2026')),
                  PopupMenuItem(value: '2025', child: Text('2025')),
                ],
                child: _ReportFilterChip(label: year),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                initialValue: granularity,
                onSelected: onGranularityChanged,
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'Month', child: Text('Month')),
                  PopupMenuItem(
                    value: 'Date Range',
                    child: Text('Date Range'),
                  ),
                ],
                child: _ReportFilterChip(
                  label: granularity,
                  icon: Icons.calendar_today_outlined,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            height: 180,
            child: CustomPaint(
              painter: _OrdersLineChartPainter(
                values: values,
                labels: granularity == 'Month'
                    ? const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun']
                    : const ['W1', 'W2', 'W3', 'W4', 'W5', 'W6'],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportFilterChip extends StatelessWidget {
  const _ReportFilterChip({required this.label, this.icon});

  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: AppDimensions.roundedDefault,
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: AppColors.textSecondary),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(width: 2),
          const Icon(Icons.keyboard_arrow_down_rounded, size: 16),
        ],
      ),
    );
  }
}

class _OrdersLineChartPainter extends CustomPainter {
  _OrdersLineChartPainter({required this.values, required this.labels});

  final List<double> values;
  final List<String> labels;

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 28.0;
    const rightPad = 12.0;
    const topPad = 12.0;
    const bottomPad = 24.0;

    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;
    const maxVal = 40.0;

    // Grid lines + Y-axis labels
    final gridPaint = Paint()
      ..color = AppColors.borderLight
      ..strokeWidth = 1;
    final axisPaint = Paint()
      ..color = AppColors.surfaceDim
      ..strokeWidth = 1;

    canvas.drawLine(
      Offset(leftPad, topPad),
      Offset(leftPad, topPad + chartH),
      axisPaint,
    );

    const ticks = [0, 20, 40];
    for (final tick in ticks) {
      final y = topPad + chartH * (1 - tick / maxVal);
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(leftPad + chartW, y),
        gridPaint,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: '$tick',
          style: const TextStyle(
            fontSize: 10,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(leftPad - tp.width - 6, y - tp.height / 2));
    }

    // Points
    final points = <Offset>[];
    for (int i = 0; i < values.length; i++) {
      final x = leftPad + (chartW * i / (values.length - 1));
      final y = topPad + chartH * (1 - (values[i] / maxVal).clamp(0.0, 1.0));
      points.add(Offset(x, y));
    }

    // Area Fill
    final areaPath = Path()..moveTo(points.first.dx, topPad + chartH);
    for (final p in points) {
      areaPath.lineTo(p.dx, p.dy);
    }
    areaPath
      ..lineTo(points.last.dx, topPad + chartH)
      ..close();

    canvas.drawPath(
      areaPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.primary.withValues(alpha: 0.22),
            AppColors.primary.withValues(alpha: 0.01),
          ],
        ).createShader(Rect.fromLTWH(leftPad, topPad, chartW, chartH)),
    );

    // Line Path
    final linePath = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 1; i < points.length; i++) {
      linePath.lineTo(points[i].dx, points[i].dy);
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Nodes + X-axis labels
    for (int i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], 4.5, Paint()..color = AppColors.primary);
      canvas.drawCircle(points[i], 2.3, Paint()..color = Colors.white);

      final lp = TextPainter(
        text: TextSpan(
          text: labels[i],
          style: const TextStyle(
            fontSize: 11,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      lp.paint(
        canvas,
        Offset(points[i].dx - lp.width / 2, topPad + chartH + 6),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _OrdersLineChartPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.labels != labels;
}

class _PayoutCycleCard extends StatelessWidget {
  const _PayoutCycleCard({
    required this.orders,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  final List<MerchantOrder> orders;
  final String selectedFilter;
  final ValueChanged<String> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    final activeOrders = orders
        .where((o) => o.status != MerchantOrderStatus.cancelled)
        .where((o) {
      if (selectedFilter == 'Paid Orders') return o.isPayoutSettled;
      if (selectedFilter == 'Unpaid Orders') return !o.isPayoutSettled;
      return true;
    }).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: AppDimensions.roundedLg,
        border: Border.all(color: AppColors.borderLight),
        boxShadow: AppDimensions.shadowCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Past Payout Cycle',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
              ),
              PopupMenuButton<String>(
                initialValue: selectedFilter,
                onSelected: onFilterChanged,
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'All Orders',
                    child: Text('All Orders'),
                  ),
                  PopupMenuItem(
                    value: 'Paid Orders',
                    child: Text('Paid Orders'),
                  ),
                  PopupMenuItem(
                    value: 'Unpaid Orders',
                    child: Text('Unpaid Orders'),
                  ),
                ],
                child: _ReportFilterChip(label: selectedFilter),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (activeOrders.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: Text('No Payouts Found')),
            )
          else
            Column(
              children: [
                for (int i = 0; i < activeOrders.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: activeOrders[i].isPayoutSettled
                                ? AppColors.emeraldTint
                                : AppColors.pendingAmberBg,
                            borderRadius: AppDimensions.roundedDefault,
                          ),
                          child: Icon(
                            activeOrders[i].isPayoutSettled
                                ? Icons.check_circle_outline_rounded
                                : Icons.schedule_rounded,
                            size: 19,
                            color: activeOrders[i].isPayoutSettled
                                ? AppColors.emeraldGreen
                                : AppColors.pendingAmberText,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '#${activeOrders[i].invoiceId}',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                              Text(
                                activeOrders[i].isPayoutSettled
                                    ? 'Settled to bank'
                                    : 'Pending settlement',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₹${activeOrders[i].discountedPrice.toStringAsFixed(0)}',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  if (i < activeOrders.length - 1) const Divider(height: 1),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
