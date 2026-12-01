import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/dashboard_summary.dart';
import '../../domain/repositories/dashboard_repository.dart';

enum DashboardStatus { initial, loading, loaded, failure }

class DashboardState {
  final DashboardStatus status;
  final DashboardSummary? summary;
  final String? errorMessage;

  const DashboardState({
    this.status = DashboardStatus.initial,
    this.summary,
    this.errorMessage,
  });
}

class DashboardCubit extends Cubit<DashboardState> {
  final DashboardRepository _repository;

  DashboardCubit({required DashboardRepository repository})
      : _repository = repository,
        super(const DashboardState());

  Future<void> loadSummary() async {
    emit(DashboardState(status: DashboardStatus.loading, summary: state.summary));
    try {
      final summary = await _repository.getSummary();
      emit(DashboardState(status: DashboardStatus.loaded, summary: summary));
    } catch (error) {
      emit(DashboardState(
        status: DashboardStatus.failure,
        summary: state.summary,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }
}
