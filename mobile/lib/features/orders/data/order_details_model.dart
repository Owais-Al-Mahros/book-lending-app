import 'package:mobile/models/order.dart';

class OrderDetailsItem {
  final String title;
  final int quantity;
  final int borrowingDays;
  final double price; // سعر النسخة الواحدة لكل مدة الاستعارة
  final DateTime? returnDate;
  final int returnedQuantity;

  const OrderDetailsItem({
    required this.title,
    required this.quantity,
    required this.borrowingDays,
    required this.price,
    required this.returnDate,
    required this.returnedQuantity,
  });

  double get lineTotal => price * quantity;

  factory OrderDetailsItem.fromJson(Map<String, dynamic> json) {
    return OrderDetailsItem(
      title: json['book']?['title'] as String? ?? 'Book',
      quantity: json['quantity'] as int,
      borrowingDays: json['borrowing_days'] as int,
      price: double.tryParse('${json['price']}') ?? 0,
      returnDate: DateTime.tryParse('${json['return_date']}'),
      returnedQuantity: json['returned_quantity'] as int? ?? 0,
    );
  }
}

class OrderDetails {
  final int id;
  final OrderStatus status;
  final String paymentStatus; // القيمة متل ما بيبعتها الباك إند
  final String address;
  final DateTime? createdAt;
  final String? cancellationReason;
  final String totalPrice;
  final List<OrderDetailsItem> items;

  const OrderDetails({
    required this.id,
    required this.status,
    required this.paymentStatus,
    required this.address,
    required this.createdAt,
    required this.cancellationReason,
    required this.totalPrice,
    required this.items,
  });

  // نفس شرط الإلغاء بـ OrderModel
  bool get canCancel =>
      status == OrderStatus.unpaid || status == OrderStatus.pending;

  String get paymentLabel => switch (paymentStatus) {
    'unpaid' => 'Unpaid',
    'paid' => 'Paid',
    'failed' => 'Failed',
    'refund_pending' => 'Refund pending',
    'refunded' => 'Refunded',
    'refund_failed' => 'Refund failed',
    _ => 'Unknown',
  };

  factory OrderDetails.fromJson(Map<String, dynamic> json) {
    return OrderDetails(
      id: json['id'] as int,
      status: OrderStatus.fromString(json['status'] as String?),
      paymentStatus: json['payment_status'] as String? ?? '',
      address: json['delivery_address'] as String? ?? '—',
      createdAt: DateTime.tryParse('${json['created_at']}')?.toLocal(),
      cancellationReason: json['cancellation_reason'] as String?,
      totalPrice: '${json['total_price']}',
      items: (json['items'] as List? ?? const [])
          .map(
            (item) => OrderDetailsItem.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }
}
