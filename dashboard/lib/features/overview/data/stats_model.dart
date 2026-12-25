import 'package:dashboard/features/overview/data/top_book_model.dart';
import 'package:dashboard/features/orders/data/order_status.dart';

class StatsModel {
  final int totalBooks;
  final int totalUsers;
  final int totalBorrowed;
  final List<TopBookModel> topBooks;
  final Map<OrderStatus, int> ordersByStatus;

  StatsModel({
    required this.totalBooks,
    required this.totalUsers,
    required this.totalBorrowed,
    required this.topBooks,
    required this.ordersByStatus,
  });

  factory StatsModel.fromJson(Map<String, dynamic> json) {
    return StatsModel(
      totalBooks: json['total_books'] as int,
      totalUsers: json['total_users'] as int,
      totalBorrowed: json['total_borrowed'] as int,
      topBooks: (json['top_books'] as List)
          .map((book) => TopBookModel.fromJson(book as Map<String, dynamic>))
          .toList(),
      ordersByStatus: (json['orders_by_status'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(OrderStatus.fromApi(key), value as int),
      ),
    );
  }
}
