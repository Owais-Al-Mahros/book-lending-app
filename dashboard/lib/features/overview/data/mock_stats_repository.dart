import 'package:dashboard/features/overview/data/stats_model.dart';
import 'package:dashboard/features/overview/data/stats_repository.dart';

class MockStatsRepository implements StatsRepository {
  @override
  Future<StatsModel> getStats() async {
    await Future.delayed(Duration(milliseconds: 700));
    return StatsModel.fromJson(_json);
  }

  static const _json = {
    "total_books": 120,
    "total_users": 45,
    "total_borrowed": 310,
    "top_books": [
      {
        "id": 1,
        "title": "Clean Code",
        "author": "Robert Martin",
        "borrow_count": 34,
      },
    ],
    "orders_by_status": {
      "preparing": 2,
      "sent": 2,
      "received": 3,
      "cancelled": 1,
    },
  };
}
