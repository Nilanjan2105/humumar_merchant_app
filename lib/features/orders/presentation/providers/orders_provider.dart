import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/order_models.dart';

class OrdersState {
  const OrdersState({
    required this.orders,
    this.selectedStatusFilter, // null => All
    this.bluetoothPrinterConnected = false,
    this.filterCriteria = const OrderFilterCriteria(),
  });

  final List<MerchantOrder> orders;
  final MerchantOrderStatus? selectedStatusFilter;
  final bool bluetoothPrinterConnected;
  final OrderFilterCriteria filterCriteria;

  int countForStatus(MerchantOrderStatus? status) {
    if (status == null) return orders.length;
    return orders.where((o) => o.status == status).length;
  }

  List<MerchantOrder> get filteredOrders {
    final now = DateTime.now();
    return orders.where((order) {
      if (selectedStatusFilter != null &&
          order.status != selectedStatusFilter) {
        return false;
      }

      if (filterCriteria.orderTime == 'Today') {
        final isToday = order.createdAt.year == now.year &&
            order.createdAt.month == now.month &&
            order.createdAt.day == now.day;
        if (!isToday) return false;
      } else if (filterCriteria.orderTime == 'Last 7 Days') {
        if (now.difference(order.createdAt).inDays > 7) return false;
      }

      if (filterCriteria.deliveryMode != null &&
          order.deliveryMode != filterCriteria.deliveryMode) {
        return false;
      }

      if (filterCriteria.paymentFilter == 'Paid Only' && !order.isPaid) {
        return false;
      } else if (filterCriteria.paymentFilter == 'Unpaid' && order.isPaid) {
        return false;
      }

      final q = filterCriteria.customerQuery.trim().toLowerCase();
      if (q.isNotEmpty) {
        final matchName = order.customerName.toLowerCase().contains(q);
        final matchInv = order.invoiceId.toLowerCase().contains(q);
        if (!matchName && !matchInv) return false;
      }

      return true;
    }).toList();
  }

  OrdersState copyWith({
    List<MerchantOrder>? orders,
    MerchantOrderStatus? selectedStatusFilter,
    bool clearStatusFilter = false,
    bool? bluetoothPrinterConnected,
    OrderFilterCriteria? filterCriteria,
  }) {
    return OrdersState(
      orders: orders ?? this.orders,
      selectedStatusFilter: clearStatusFilter
          ? null
          : (selectedStatusFilter ?? this.selectedStatusFilter),
      bluetoothPrinterConnected:
          bluetoothPrinterConnected ?? this.bluetoothPrinterConnected,
      filterCriteria: filterCriteria ?? this.filterCriteria,
    );
  }
}

class OrdersNotifier extends StateNotifier<OrdersState> {
  OrdersNotifier() : super(OrdersState(orders: _seedOrders()));

  static List<MerchantOrder> _seedOrders() {
    final now = DateTime.now();
    return [
      MerchantOrder(
        id: 'ord-1048',
        invoiceId: 'HM-2026-1048',
        customerId: 'cust-01',
        customerName: 'Ananya Sen',
        customerPhone: '+91 98301 22410',
        deliveryLocality: 'Park Street, Sector 3',
        items: const [
          OrderItemLine(
            orderId: 'ord-1048',
            itemId: 101,
            itemName: 'Aashirvaad Shudh Chakki Atta',
            quantity: 1,
            unitLabel: '5 KG',
            unitPrice: 265,
          ),
          OrderItemLine(
            orderId: 'ord-1048',
            itemId: 102,
            itemName: 'Amul Taaza Fresh Toned Milk',
            quantity: 2,
            unitLabel: '1 Litre',
            unitPrice: 56,
          ),
          OrderItemLine(
            orderId: 'ord-1048',
            itemId: 103,
            itemName: 'Tata Salt Vacuum Evaporated',
            quantity: 1,
            unitLabel: '1 KG',
            unitPrice: 28,
          ),
        ],
        totalPrice: 430,
        discount: 25,
        discountedPrice: 405,
        status: MerchantOrderStatus.newOrder,
        createdAt: now.subtract(const Duration(minutes: 4)),
        deliveryVerificationOtp: '4821',
        deliveryMode: OrderDeliveryMode.express,
        isPaid: true,
        isPayoutSettled: false,
      ),
      MerchantOrder(
        id: 'ord-1047',
        invoiceId: 'HM-2026-1047',
        customerId: 'cust-02',
        customerName: 'Sourav Chatterjee',
        customerPhone: '+91 90074 55109',
        deliveryLocality: 'Camac Street, Block B',
        items: const [
          OrderItemLine(
            orderId: 'ord-1047',
            itemId: 104,
            itemName: 'Fortune Sunlite Refined Oil',
            quantity: 2,
            unitLabel: '1 Litre',
            unitPrice: 148,
          ),
          OrderItemLine(
            orderId: 'ord-1047',
            itemId: 105,
            itemName: 'MDH Garam Masala',
            quantity: 2,
            unitLabel: '100 Gram',
            unitPrice: 82,
          ),
        ],
        totalPrice: 495,
        discount: 35,
        discountedPrice: 460,
        status: MerchantOrderStatus.pending,
        createdAt: now.subtract(const Duration(minutes: 14)),
        deliveryVerificationOtp: '7194',
        deliveryPartnerId: 'dp-01',
        deliveryPartnerName: 'Nilanjan Paul',
        timeToArriveMinutes: 6,
        deliveryMode: OrderDeliveryMode.express,
        isPaid: true,
        isPayoutSettled: false,
      ),
      MerchantOrder(
        id: 'ord-1046',
        invoiceId: 'HM-2026-1046',
        customerId: 'cust-03',
        customerName: 'Priya Mukherjee',
        customerPhone: '+91 98312 66402',
        deliveryLocality: 'Ballygunge Circular Rd',
        items: const [
          OrderItemLine(
            orderId: 'ord-1046',
            itemId: 106,
            itemName: 'Kwality Wall\'s Belgian Chocolate',
            quantity: 1,
            unitLabel: '700 ml',
            unitPrice: 245,
          ),
          OrderItemLine(
            orderId: 'ord-1046',
            itemId: 107,
            itemName: 'Real Fruit Power Mango Juice',
            quantity: 2,
            unitLabel: '1 Litre',
            unitPrice: 110,
          ),
        ],
        totalPrice: 490,
        discount: 25,
        discountedPrice: 465,
        status: MerchantOrderStatus.orderReady,
        createdAt: now.subtract(const Duration(minutes: 26)),
        deliveryVerificationOtp: '3059',
        deliveryPartnerId: 'dp-02',
        deliveryPartnerName: 'Arjun Sen',
        timeToArriveMinutes: 2,
        deliveryMode: OrderDeliveryMode.express,
        isPaid: false,
        isPayoutSettled: false,
      ),
      MerchantOrder(
        id: 'ord-1045',
        invoiceId: 'HM-2026-1045',
        customerId: 'cust-04',
        customerName: 'Debashis Roy',
        customerPhone: '+91 97480 11298',
        deliveryLocality: 'Shakespeare Sarani',
        items: const [
          OrderItemLine(
            orderId: 'ord-1045',
            itemId: 108,
            itemName: 'India Gate Basmati Rice Classic',
            quantity: 1,
            unitLabel: '5 KG',
            unitPrice: 640,
          ),
        ],
        totalPrice: 690,
        discount: 50,
        discountedPrice: 640,
        status: MerchantOrderStatus.dispatched,
        createdAt: now.subtract(const Duration(minutes: 42)),
        deliveryVerificationOtp: '9912',
        deliveryPartnerId: 'dp-01',
        deliveryPartnerName: 'Nilanjan Paul',
        timeToArriveMinutes: 4,
        deliveryMode: OrderDeliveryMode.express,
        isPaid: true,
        isPayoutSettled: false,
      ),
      MerchantOrder(
        id: 'ord-1044',
        invoiceId: 'HM-2026-1044',
        customerId: 'cust-05',
        customerName: 'Rituja Das',
        customerPhone: '+91 98300 44123',
        deliveryLocality: 'Elgin Road, Bhawanipore',
        items: const [
          OrderItemLine(
            orderId: 'ord-1044',
            itemId: 102,
            itemName: 'Amul Butter Pasteurised',
            quantity: 2,
            unitLabel: '500 Gram',
            unitPrice: 275,
          ),
          OrderItemLine(
            orderId: 'ord-1044',
            itemId: 101,
            itemName: 'Everest Turmeric Powder',
            quantity: 2,
            unitLabel: '200 Gram',
            unitPrice: 64,
          ),
        ],
        totalPrice: 710,
        discount: 32,
        discountedPrice: 678,
        status: MerchantOrderStatus.completed,
        createdAt: now.subtract(const Duration(hours: 2, minutes: 10)),
        deliveryVerificationOtp: '6401',
        deliveryPartnerId: 'dp-03',
        deliveryPartnerName: 'Subham Mondal',
        deliveryMode: OrderDeliveryMode.scheduled,
        isPaid: true,
        isPayoutSettled: true,
      ),
      MerchantOrder(
        id: 'ord-1043',
        invoiceId: 'HM-2026-1043',
        customerId: 'cust-06',
        customerName: 'Kunal Bose',
        customerPhone: '+91 98741 80012',
        deliveryLocality: 'Minto Park',
        items: const [
          OrderItemLine(
            orderId: 'ord-1043',
            itemId: 107,
            itemName: 'Coca-Cola Zero Sugar Pack',
            quantity: 3,
            unitLabel: '750 ml',
            unitPrice: 40,
          ),
        ],
        totalPrice: 120,
        discount: 0,
        discountedPrice: 120,
        status: MerchantOrderStatus.cancelled,
        createdAt: now.subtract(const Duration(hours: 4)),
        deliveryVerificationOtp: '1102',
        deliveryMode: OrderDeliveryMode.selfPickup,
        isPaid: false,
        isPayoutSettled: false,
      ),
    ];
  }

  void selectStatusFilter(MerchantOrderStatus? status) {
    if (status == null) {
      state = state.copyWith(clearStatusFilter: true);
    } else {
      state = state.copyWith(selectedStatusFilter: status);
    }
  }

  void toggleBluetoothPrinter() {
    state = state.copyWith(
      bluetoothPrinterConnected: !state.bluetoothPrinterConnected,
    );
  }

  void updateFilterCriteria(OrderFilterCriteria criteria) {
    state = state.copyWith(filterCriteria: criteria);
  }

  void clearFilters() {
    state = state.copyWith(filterCriteria: const OrderFilterCriteria());
  }

  void updateOrderStatus(String orderId, MerchantOrderStatus nextStatus) {
    final updated = state.orders.map((order) {
      if (order.id != orderId) return order;
      return order.copyWith(
        status: nextStatus,
        deliveryPartnerId:
            order.deliveryPartnerId ??
                (nextStatus == MerchantOrderStatus.pending ? 'dp-01' : null),
        deliveryPartnerName:
            order.deliveryPartnerName ??
                (nextStatus == MerchantOrderStatus.pending
                    ? 'Nilanjan Paul'
                    : null),
        timeToArriveMinutes:
            nextStatus == MerchantOrderStatus.orderReady ? 3 : order.timeToArriveMinutes,
        isPayoutSettled:
            nextStatus == MerchantOrderStatus.completed ? true : order.isPayoutSettled,
      );
    }).toList();
    state = state.copyWith(orders: updated);
  }
}

final ordersProvider =
    StateNotifierProvider<OrdersNotifier, OrdersState>((ref) {
  return OrdersNotifier();
});
