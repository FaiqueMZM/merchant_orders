import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/dashboard_models.dart';
import '../data/dashboard_repository.dart';

// Events
sealed class DashboardEvent {}

class DashboardRequested extends DashboardEvent {
  // silent: refresh without the loading spinner and keep old data on failure.
  DashboardRequested({this.silent = false});
  final bool silent;
}

// States
sealed class DashboardState {}

class DashboardInitial extends DashboardState {}

class DashboardLoading extends DashboardState {}

class DashboardLoaded extends DashboardState {
  DashboardLoaded(this.summary, {this.refreshError});
  final DashboardSummary summary;

  final String? refreshError;
}

class DashboardFailure extends DashboardState {
  DashboardFailure(this.message);
  final String message;
}

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc(this._repository) : super(DashboardInitial()) {
    on<DashboardRequested>(_onRequested);
  }

  final DashboardRepository _repository;

  Future<void> _onRequested(
    DashboardRequested event,
    Emitter<DashboardState> emit,
  ) async {
    final current = state;
    if (!event.silent) emit(DashboardLoading());

    try {
      final summary = await _repository.fetchSummary();
      emit(DashboardLoaded(summary));
    } on DashboardException catch (e) {
      if (event.silent && current is DashboardLoaded) {
        emit(DashboardLoaded(current.summary, refreshError: e.message));
      } else {
        emit(DashboardFailure(e.message));
      }
    }
  }
}
