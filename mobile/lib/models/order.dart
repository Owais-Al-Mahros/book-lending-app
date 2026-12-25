enum OrderStatus {
  pending('Pending'),
  shipped('Shipped'),
  received('Received'),
  unknown('Unknown');

  final String label;
  const OrderStatus(this.label);

  static OrderStatus fromString(String? value) {
    return OrderStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => OrderStatus.unknown,
    );
  }
}

class OrderModel {
  final int orderId;
  final String bookName;
  final OrderStatus status;
  final DateTime? startDate;
  final DateTime? endDate;

  OrderModel({
    required this.orderId,
    required this.bookName,
    required this.status,
    required this.startDate,
    required this.endDate,
  });

  factory OrderModel.fromJSON(Map<String, dynamic> json) {
    return OrderModel(
      orderId: json['id'] as int,
      bookName: json['bookName'] as String,
      status: OrderStatus.fromString(json['state'] as String?),
      startDate: _parseDate(json['startDate']),
      endDate: _parseDate(json['endDate']),
    );
  }
  static DateTime? _parseDate(dynamic value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
