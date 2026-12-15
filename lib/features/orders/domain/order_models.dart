// Domain models mapped to `order`, `order_items`, and
// `delivary_current_status_RADIS` in Hamumar.pdf, extended with merchant
// preparation workflow states (New, Pending, Order Ready, Dispatched, Completed, Cancelled).

enum MerchantOrderStatus {
  newOrder('New'),
  pending('Pending'),
  orderReady('Order Ready'),
  dispatched('Dispatched'),
  completed('Completed'),
  cancelled('Cancelled');

  const MerchantOrderStatus(this.label);
  final String label;
}

enum OrderDeliveryMode {
  express('Express 15 min'),
  scheduled('Scheduled Slot'),
  selfPickup('Self Pickup');

  const OrderDeliveryMode(this.label);
  final String label;
}

class OrderItemLine {
  const OrderItemLine({
    required this.orderId,
    required this.itemId,
    required this.itemName,
    required this.quantity,
    required this.unitLabel,
    required this.unitPrice,
  });

  final String orderId;
  final int itemId;
  final String itemName;
  final int quantity;
  final String unitLabel;
  final double unitPrice;

  double get lineTotal => quantity * unitPrice;
}

class MerchantOrder {
  const MerchantOrder({
    required this.id,
    required this.invoiceId,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.deliveryLocality,
    required this.items,
    required this.totalPrice,
    required this.discount,
    required this.discountedPrice,
    required this.status,
    required this.createdAt,
    required this.deliveryVerificationOtp,
    this.deliveryPartnerId,
    this.deliveryPartnerName,
    this.timeToArriveMinutes,
    this.deliveryMode = OrderDeliveryMode.express,
    this.isPaid = true,
    this.isPayoutSettled = false,
  });

  final String id;
  final String invoiceId;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String deliveryLocality;
  final List<OrderItemLine> items;
  final double totalPrice;
  final double discount;
  final double discountedPrice;
  final MerchantOrderStatus status;
  final DateTime createdAt;
  final String deliveryVerificationOtp;
  final String? deliveryPartnerId;
  final String? deliveryPartnerName;
  final int? timeToArriveMinutes;
  final OrderDeliveryMode deliveryMode;
  final bool isPaid;
  final bool isPayoutSettled;

  int get totalItemCount =>
      items.fold<int>(0, (sum, line) => sum + line.quantity);

  MerchantOrder copyWith({
    MerchantOrderStatus? status,
    String? deliveryPartnerId,
    String? deliveryPartnerName,
    int? timeToArriveMinutes,
    bool? isPayoutSettled,
  }) {
    return MerchantOrder(
      id: id,
      invoiceId: invoiceId,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      deliveryLocality: deliveryLocality,
      items: items,
      totalPrice: totalPrice,
      discount: discount,
      discountedPrice: discountedPrice,
      status: status ?? this.status,
      createdAt: createdAt,
      deliveryVerificationOtp: deliveryVerificationOtp,
      deliveryPartnerId: deliveryPartnerId ?? this.deliveryPartnerId,
      deliveryPartnerName: deliveryPartnerName ?? this.deliveryPartnerName,
      timeToArriveMinutes: timeToArriveMinutes ?? this.timeToArriveMinutes,
      deliveryMode: deliveryMode,
      isPaid: isPaid,
      isPayoutSettled: isPayoutSettled ?? this.isPayoutSettled,
    );
  }
}

class OrderFilterCriteria {
  const OrderFilterCriteria({
    this.orderTime = 'All Time',
    this.deliveryMode,
    this.paymentFilter = 'All',
    this.customerQuery = '',
  });

  final String orderTime; // All Time, Today, Last 7 Days
  final OrderDeliveryMode? deliveryMode;
  final String paymentFilter; // All, Paid Only, COD / Unpaid
  final String customerQuery;

  bool get hasActiveFilters =>
      orderTime != 'All Time' ||
      deliveryMode != null ||
      paymentFilter != 'All' ||
      customerQuery.trim().isNotEmpty;

  OrderFilterCriteria copyWith({
    String? orderTime,
    OrderDeliveryMode? deliveryMode,
    bool clearDeliveryMode = false,
    String? paymentFilter,
    String? customerQuery,
  }) {
    return OrderFilterCriteria(
      orderTime: orderTime ?? this.orderTime,
      deliveryMode:
          clearDeliveryMode ? null : (deliveryMode ?? this.deliveryMode),
      paymentFilter: paymentFilter ?? this.paymentFilter,
      customerQuery: customerQuery ?? this.customerQuery,
    );
  }
}
