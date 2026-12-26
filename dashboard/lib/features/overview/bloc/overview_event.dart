import 'package:equatable/equatable.dart';

sealed class OverviewEvent extends Equatable {
  const OverviewEvent();

  @override
  List<Object> get props => [];
}

class OverviewLoadRequested extends OverviewEvent {
  const OverviewLoadRequested();
}
