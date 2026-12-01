import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/driver.dart';
import '../../domain/repositories/driver_repository.dart';

enum DriverLoadStatus { initial, loading, loaded, saving, failure }

class DriverState {
  final DriverLoadStatus status;
  final List<Driver> drivers;
  final List<Driver> allDrivers;
  final String query;
  final String? statusFilter;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool first;
  final bool last;
  final String? errorMessage;

  const DriverState({
    this.status = DriverLoadStatus.initial,
    this.drivers = const [],
    this.allDrivers = const [],
    this.query = '',
    this.statusFilter,
    this.page = 0,
    this.size = 10,
    this.totalElements = 0,
    this.totalPages = 0,
    this.first = true,
    this.last = true,
    this.errorMessage,
  });

  DriverState copyWith({
    DriverLoadStatus? status,
    List<Driver>? drivers,
    List<Driver>? allDrivers,
    String? query,
    String? statusFilter,
    bool clearStatusFilter = false,
    int? page,
    int? size,
    int? totalElements,
    int? totalPages,
    bool? first,
    bool? last,
    String? errorMessage,
    bool clearError = false,
  }) {
    return DriverState(
      status: status ?? this.status,
      drivers: drivers ?? this.drivers,
      allDrivers: allDrivers ?? this.allDrivers,
      query: query ?? this.query,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      page: page ?? this.page,
      size: size ?? this.size,
      totalElements: totalElements ?? this.totalElements,
      totalPages: totalPages ?? this.totalPages,
      first: first ?? this.first,
      last: last ?? this.last,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class DriverCubit extends Cubit<DriverState> {
  final DriverRepository _repository;

  DriverCubit({required DriverRepository repository})
      : _repository = repository,
        super(const DriverState());

  Future<void> loadDrivers({
    String? query,
    String? statusFilter,
    bool clearStatusFilter = false,
    int? page,
    int? size,
  }) async {
    final nextState = state.copyWith(
      status: DriverLoadStatus.loading,
      query: query,
      statusFilter: statusFilter,
      clearStatusFilter: clearStatusFilter,
      page: page,
      size: size,
      clearError: true,
    );
    emit(nextState);

    try {
      final result = await _repository.getDrivers(
        query: nextState.query,
        status: nextState.statusFilter,
        page: nextState.page,
        size: nextState.size,
      );
      emit(nextState.copyWith(
        status: DriverLoadStatus.loaded,
        drivers: result.content,
        page: result.page,
        size: result.size,
        totalElements: result.totalElements,
        totalPages: result.totalPages,
        first: result.first,
        last: result.last,
      ));
    } catch (error) {
      emit(nextState.copyWith(
        status: DriverLoadStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<void> loadAllDrivers() async {
    try {
      final all = await _repository.getAllDrivers();
      emit(state.copyWith(allDrivers: all));
    } catch (_) {
      // Non-fatal for dropdown prefetch
    }
  }

  Future<bool> saveDriver(Driver driver) async {
    emit(state.copyWith(status: DriverLoadStatus.saving, clearError: true));
    try {
      if (driver.id == null) {
        await _repository.addDriver(driver);
      } else {
        await _repository.updateDriver(driver);
      }
      await Future.wait([loadDrivers(), loadAllDrivers()]);
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: DriverLoadStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
      return false;
    }
  }

  Future<bool> deleteDriver(int id) async {
    emit(state.copyWith(status: DriverLoadStatus.saving, clearError: true));
    try {
      await _repository.deleteDriver(id);
      await Future.wait([loadDrivers(), loadAllDrivers()]);
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: DriverLoadStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
      return false;
    }
  }
}
