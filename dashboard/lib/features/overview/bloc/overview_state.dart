import 'package:dashboard/features/overview/data/stats_model.dart';
import 'package:equatable/equatable.dart';

sealed class OverviewState extends Equatable {
  const OverviewState();

  @override
  List<Object> get props => [];
}

class OverviewInitial extends OverviewState {
  const OverviewInitial();
}

class OverviewLoading extends OverviewState {
  const OverviewLoading();
}

class OverviewSuccess extends OverviewState {
  final StatsModel stats;

  const OverviewSuccess({required this.stats});

  @override
  List<Object> get props => [stats];
}

class OverviewFailure extends OverviewState {
  final String message;

  const OverviewFailure({required this.message});

  @override
  List<Object> get props => [message];
}
