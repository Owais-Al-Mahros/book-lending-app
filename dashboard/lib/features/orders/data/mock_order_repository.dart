import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:dashboard/features/orders/data/order_repository.dart';
import 'package:dashboard/features/orders/data/order_status.dart';

class MockOrderRepository implements OrderRepository {
  late final List<OrderModel> _orders = _json.map(OrderModel.fromJson).toList();

  @override
  Future<List<OrderModel>> getOrders() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return List.of(_orders);
  }

  @override
  Future<OrderModel> updateStatus(int orderId, OrderStatus newStatus) async {
    await Future.delayed(const Duration(milliseconds: 700));
    int index = _orders.indexWhere((x) => x.id == orderId);
    if (index == -1) throw Exception('Order not found');
    OrderModel order = _orders[index];
    final isValid =
        (order.status == OrderStatus.preparing &&
            newStatus == OrderStatus.sent) ||
        (order.status == OrderStatus.sent && newStatus == OrderStatus.received);

    if (!isValid) {
      throw Exception('Invalid order status transition');
    }
    final update = order.copyWith(status: newStatus);
    _orders[index] = update;
    return update;
  }

  @override
  Future<OrderModel> returnBooks(int orderId, int itemId, int quantity) async {
    await Future.delayed(const Duration(milliseconds: 700));
    final index = _orders.indexWhere((x) => x.id == orderId);
    if (index == -1) throw Exception('Order not found');
    final order = _orders[index];
    if (order.status != OrderStatus.received) {
      throw Exception('This order is not eligible for return.');
    }

    final items = order.items
        .map(
          (item) => item.id == itemId
              ? item.copyWith(
                  returnedQuantity: item.returnedQuantity + quantity,
                )
              : item,
        )
        .toList();
    final allReturned = items.every((item) => item.remainingQuantity == 0);

    final update = order.copyWith(
      items: items,
      status: allReturned ? OrderStatus.returned : null,
    );
    _orders[index] = update;
    return update;
  }

  final List<Map<String, dynamic>> _json = [
    // 1) preparing: كتاب واحد
    {
      'id': 1,
      'user_id': 4,
      'borrower': {'name': 'Sara Ahmad', 'phone': '091100004'},
      'delivery_address': 'Street 4, Damascus, Syria',
      'status': 'preparing',
      'payment_status': 'paid',
      'created_at': '2026-12-21T08:15:00.000000Z',
      'items': [
        {
          'id': 101,
          'book': {'title': 'Clean Code'},
          'quantity': 2,
          'borrowing_days': 7,
          'price': '10.50',
          'return_date': null,
          'returned_quantity': 0,
        },
      ],
    },
    // 2) preparing: كتابين
    {
      'id': 2,
      'user_id': 5,
      'borrower': {'name': 'Omar Khaled', 'phone': '091100005'},
      'delivery_address': 'Street 5, Damascus, Syria',
      'status': 'preparing',
      'payment_status': 'paid',
      'created_at': '2026-12-21T10:40:00.000000Z',
      'items': [
        {
          'id': 102,
          'book': {'title': 'The Pragmatic Programmer'},
          'quantity': 1,
          'borrowing_days': 14,
          'price': '16.80',
          'return_date': null,
          'returned_quantity': 0,
        },
        {
          'id': 103,
          'book': {'title': 'Design Patterns'},
          'quantity': 1,
          'borrowing_days': 7,
          'price': '14.00',
          'return_date': null,
          'returned_quantity': 0,
        },
      ],
    },
    // 3) sent: كتاب واحد
    {
      'id': 3,
      'user_id': 6,
      'borrower': {'name': 'Lina Hasan', 'phone': '091100006'},
      'delivery_address': 'Street 6, Damascus, Syria',
      'status': 'sent',
      'payment_status': 'paid',
      'created_at': '2026-12-20T09:30:00.000000Z',
      'items': [
        {
          'id': 104,
          'book': {'title': 'Refactoring'},
          'quantity': 1,
          'borrowing_days': 10,
          'price': '18.00',
          'return_date': null,
          'returned_quantity': 0,
        },
      ],
    },
    // 4) sent: ثلاث كتب
    {
      'id': 4,
      'user_id': 4,
      'borrower': {'name': 'Sara Ahmad', 'phone': '091100004'},
      'delivery_address': 'Street 4, Damascus, Syria',
      'status': 'sent',
      'payment_status': 'paid',
      'created_at': '2026-12-19T14:05:00.000000Z',
      'items': [
        {
          'id': 105,
          'book': {'title': 'Introduction to Algorithms'},
          'quantity': 1,
          'borrowing_days': 14,
          'price': '35.00',
          'return_date': null,
          'returned_quantity': 0,
        },
        {
          'id': 106,
          'book': {'title': 'Head First Java'},
          'quantity': 2,
          'borrowing_days': 7,
          'price': '7.00',
          'return_date': null,
          'returned_quantity': 0,
        },
        {
          'id': 107,
          'book': {'title': 'Eloquent JavaScript'},
          'quantity': 1,
          'borrowing_days': 5,
          'price': '5.00',
          'return_date': null,
          'returned_quantity': 0,
        },
      ],
    },
    // 5) received: متأخر (return_date فات ولا شي انرجع)
    {
      'id': 5,
      'user_id': 7,
      'borrower': {'name': 'Yazan Ali', 'phone': '091100007'},
      'delivery_address': 'Street 7, Damascus, Syria',
      'status': 'received',
      'payment_status': 'paid',
      'created_at': '2026-12-10T11:20:00.000000Z',
      'items': [
        {
          'id': 108,
          'book': {'title': 'Clean Code'},
          'quantity': 2,
          'borrowing_days': 7,
          'price': '10.50',
          'return_date': '2026-12-19',
          'returned_quantity': 0,
        },
      ],
    },
    // 6) received: إرجاع جزئي + كتاب لسا ما انرجع
    {
      'id': 6,
      'user_id': 8,
      'borrower': {'name': 'Huda Nasser', 'phone': '091100008'},
      'delivery_address': 'Street 8, Damascus, Syria',
      'status': 'received',
      'payment_status': 'paid',
      'created_at': '2026-12-14T16:45:00.000000Z',
      'items': [
        {
          'id': 109,
          'book': {'title': 'Design Patterns'},
          'quantity': 2,
          'borrowing_days': 14,
          'price': '28.00',
          'return_date': '2026-12-29',
          'returned_quantity': 1,
        },
        {
          'id': 110,
          'book': {'title': 'The Pragmatic Programmer'},
          'quantity': 1,
          'borrowing_days': 7,
          'price': '8.40',
          'return_date': '2026-12-22',
          'returned_quantity': 0,
        },
      ],
    },
    // 7) received: كلشي انرجع
    {
      'id': 7,
      'user_id': 5,
      'borrower': {'name': 'Omar Khaled', 'phone': '091100005'},
      'delivery_address': 'Street 5, Damascus, Syria',
      'status': 'received',
      'payment_status': 'paid',
      'created_at': '2026-12-01T09:00:00.000000Z',
      'items': [
        {
          'id': 111,
          'book': {'title': 'Head First Java'},
          'quantity': 1,
          'borrowing_days': 7,
          'price': '7.00',
          'return_date': '2026-12-09',
          'returned_quantity': 1,
        },
      ],
    },
    // 8) cancelled: لاختبار شكل الحالة الملغية
    {
      'id': 8,
      'user_id': 9,
      'borrower': {'name': 'Karim Saleh', 'phone': '091100009'},
      'delivery_address': 'Street 9, Damascus, Syria',
      'status': 'cancelled',
      'payment_status': 'paid',
      'created_at': '2026-12-18T13:10:00.000000Z',
      'items': [
        {
          'id': 112,
          'book': {'title': 'Refactoring'},
          'quantity': 1,
          'borrowing_days': 7,
          'price': '12.60',
          'return_date': null,
          'returned_quantity': 0,
        },
      ],
    },
  ];
}
