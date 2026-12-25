import 'package:mobile/features/cart/bloc/cart_cubit.dart';
import 'package:mobile/models/book.dart';

enum OrderStatus {
  unpaid('Unpaid'),
  pending('Pending'),
  shipped('Shipped'),
  received('Received'),
  returned('Returned'),
  cancelled('Cancelled'),
  unknown('Unknown');

  final String label;
  const OrderStatus(this.label);

  // أسماء الحالات بالباك إند
  static OrderStatus fromString(String? value) => switch (value) {
        'pending_payment' => OrderStatus.unpaid,
        'preparing' => OrderStatus.pending,
        'sent' => OrderStatus.shipped,
        'received' => OrderStatus.received,
        'returned' => OrderStatus.returned,
        'cancelled' => OrderStatus.cancelled,
        _ => OrderStatus.unknown,
      };
}

class OrderModel {
  final int orderId;
  final String bookName;
  final OrderStatus status;
  final DateTime? startDate;
  final DateTime? endDate;
  final Map<int, int> remainingItems; // رقم عنصر الطلب: كم نسخة لسا ما رجعت

  // لصفحة الدفع، إذا الطلب لسا ما اندفع
  final String totalPrice;
  final String address;
  final DateTime? payUntil;
  final List<CartItem> unpaidItems;

  OrderModel({
    required this.orderId,
    required this.bookName,
    required this.status,
    required this.startDate,
    required this.endDate,
    this.remainingItems = const {},
    this.totalPrice = '',
    this.address = '',
    this.payUntil,
    this.unpaidItems = const [],
  });

  // الباك إند بيسمح بالإلغاء قبل ما ينبعت الطلب بس
  bool get canCancel =>
      status == OrderStatus.unpaid || status == OrderStatus.pending;

  // الدفع مسموح لحد ما تخلص مهلة الـ 15 دقيقة
  bool get canPay =>
      status == OrderStatus.unpaid &&
      payUntil != null &&
      DateTime.now().isBefore(payUntil!);

  // متأخر: مرق يوم الإرجاع والكتب لسا ما رجعت
  bool get isOverdue {
    if (status != OrderStatus.received || endDate == null) return false;
    final now = DateTime.now();
    return endDate!.isBefore(DateTime(now.year, now.month, now.day));
  }

  // الإرجاع بس بعد ما يستلم المستعير الكتب
  bool get canReturn =>
      status == OrderStatus.received && remainingItems.isNotEmpty;

  factory OrderModel.fromJSON(Map<String, dynamic> json) {
    final items = json['items'] as List;
    final status = OrderStatus.fromString(json['status'] as String?);

    // أقرب موعد إرجاع بين الكتب اللي لسا ما رجعت
    DateTime? endDate;
    for (final item in items) {
      final date = _parseDate(item['return_date']);
      if (date == null || item['remaining_quantity'] == 0) continue;
      if (endDate == null || date.isBefore(endDate)) endDate = date;
    }

    return OrderModel(
      orderId: json['id'] as int,
      // الطلب ممكن يكون فيه أكتر من كتاب
      bookName: items
          .map((item) =>
              '${item['book']?['title'] ?? 'Book'} × ${item['quantity']}')
          .join('\n'),
      status: status,
      startDate: _parseDate(json['created_at'])?.toLocal(),
      endDate: endDate,
      remainingItems: {
        for (final item in items)
          if (item['remaining_quantity'] > 0)
            item['id'] as int: item['remaining_quantity'] as int,
      },
      totalPrice: '${json['total_price']}',
      address: json['delivery_address'] as String? ?? '',
      payUntil: _parseDate(json['payment_expires_at']),
      unpaidItems: status == OrderStatus.unpaid
          ? items.map(_toCartItem).toList()
          : const [],
    );
  }

  static CartItem _toCartItem(dynamic item) {
    final days = item['borrowing_days'] as int;
    // السعر وقت الطلب، مو سعر الكتاب الحالي
    final dayPrice = double.parse('${item['price']}') / days;
    return CartItem(
      book: BookModel.fromMap({
        ...item['book'],
        'categories': const [],
        'price': dayPrice.toStringAsFixed(2),
      }),
      days: days,
      quantity: item['quantity'] as int,
    );
  }

  static DateTime? _parseDate(dynamic value) {
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
