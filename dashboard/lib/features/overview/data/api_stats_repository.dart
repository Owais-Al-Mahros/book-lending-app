import 'package:dashboard/core/network/api_client.dart';
import 'package:dashboard/core/network/api_constants.dart';
import 'package:dashboard/core/network/api_exception.dart';
import 'package:dashboard/features/orders/data/order_model.dart';
import 'package:dashboard/features/orders/data/order_repository.dart';
import 'package:dashboard/features/orders/data/order_status.dart';
import 'package:dashboard/features/overview/data/stats_model.dart';
import 'package:dashboard/features/overview/data/stats_repository.dart';
import 'package:dashboard/features/overview/data/top_book_model.dart';
import 'package:dio/dio.dart';

/// The server has no single "stats" endpoint, so we build the numbers from:
///  - GET /books?per_page=1       -> meta.total  (number of books)
///  - GET /reports/top-books      -> top borrowed books
///  - GET /reports/activity       -> total borrowed books
///  - GET /orders                 -> orders by status + number of customers
class ApiStatsRepository implements StatsRepository {
  final ApiClient _client;
  final OrderRepository _orders;

  ApiStatsRepository(this._client, this._orders);

  @override
  Future<StatsModel> getStats() async {
    try {
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final range = {'from': '2020-01-01', 'to': today};

      final results = await Future.wait([
        _client.dio.get(ApiConstants.books, queryParameters: {'per_page': 1}),
        _client.dio.get(
          ApiConstants.topBooksReport,
          queryParameters: {...range, 'limit': 3},
        ),
        _client.dio.get(ApiConstants.activityReport, queryParameters: range),
        _orders.getOrders(),
      ]);

      final booksRes = results[0] as Response;
      final topRes = results[1] as Response;
      final activityRes = results[2] as Response;
      final orders = results[3] as List<OrderModel>;

      final totalBooks = booksRes.data['data']['meta']['total'] as int;

      final topBooks = (topRes.data['data'] as List<dynamic>)
          .map(
            (b) => TopBookModel(
              id: b['id'] as int,
              title: b['title'] as String,
              author: b['author'] as String,
              // SUM() can come back as a string from MySQL
              borrowCount: int.parse(b['borrowed_quantity'].toString()),
            ),
          )
          .toList();

      final totalBorrowed = int.parse(
        activityRes.data['data']['totals']['books'].toString(),
      );

      final ordersByStatus = <OrderStatus, int>{};
      for (final order in orders) {
        ordersByStatus[order.status] = (ordersByStatus[order.status] ?? 0) + 1;
      }

      // customers = different users who have at least one order
      final customers = orders.map((o) => o.userId).toSet().length;

      return StatsModel(
        totalBooks: totalBooks,
        totalUsers: customers,
        totalBorrowed: totalBorrowed,
        topBooks: topBooks,
        ordersByStatus: ordersByStatus,
      );
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
