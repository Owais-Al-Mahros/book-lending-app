import 'package:dashboard/features/overview/bloc/overview_event.dart';
import 'package:dashboard/features/overview/bloc/overview_state.dart';
import 'package:dashboard/features/overview/data/stats_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class OverviewBloc extends Bloc<OverviewEvent, OverviewState> {
  final StatsRepository _repo;
  int _latestRequest = 0;

  OverviewBloc(this._repo) : super(const OverviewInitial()) {
    on<OverviewLoadRequested>(_onLoad);
  }

  Future<void> _onLoad(
    OverviewLoadRequested event,
    Emitter<OverviewState> emit,
  ) async {
    final request = ++_latestRequest;
    emit(const OverviewLoading());
    try {
      final stats = await _repo.getStats();
      if (request != _latestRequest) return;
      emit(OverviewSuccess(stats: stats));
    } catch (e) {
      if (request != _latestRequest) return;
      emit(OverviewFailure(message: _message(e)));
    }
  }

  String _message(Object e) => e.toString().replaceFirst('Exception: ', '');
}
