import 'package:dashboard/features/overview/data/stats_model.dart';

abstract class StatsRepository {
  Future<StatsModel> getStats();
}