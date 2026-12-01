import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/vehicle.dart';
import '../../domain/repositories/vehicle_repository.dart';

enum VehicleLoadStatus { initial, loading, loaded, saving, failure }

class VehicleState {
  final VehicleLoadStatus status;
  final List<Vehicle> vehicles;
  final String query;
  final String? statusFilter;
  final String? typeFilter;
  final String sortBy;
  final String sortDir;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool first;
  final bool last;
  final String? errorMessage;

  const VehicleState({
    this.status = VehicleLoadStatus.initial,
    this.vehicles = const [],
    this.query = '',
    this.statusFilter,
    this.typeFilter,
    this.sortBy = 'id',
    this.sortDir = 'desc',
    this.page = 0,
    this.size = 10,
    this.totalElements = 0,
    this.totalPages = 0,
    this.first = true,
    this.last = true,
    this.errorMessage,
  });

  VehicleState copyWith({
    VehicleLoadStatus? status,
    List<Vehicle>? vehicles,
    String? query,
    String? statusFilter,
    bool clearStatusFilter = false,
    String? typeFilter,
    bool clearTypeFilter = false,
    String? sortBy,
    String? sortDir,
    int? page,
    int? size,
    int? totalElements,
    int? totalPages,
    bool? first,
    bool? last,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VehicleState(
      status: status ?? this.status,
      vehicles: vehicles ?? this.vehicles,
      query: query ?? this.query,
      statusFilter:
          clearStatusFilter ? null : (statusFilter ?? this.statusFilter),
      typeFilter: clearTypeFilter ? null : (typeFilter ?? this.typeFilter),
      sortBy: sortBy ?? this.sortBy,
      sortDir: sortDir ?? this.sortDir,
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

class VehicleCubit extends Cubit<VehicleState> {
  final VehicleRepository _repository;

  VehicleCubit({required VehicleRepository repository})
      : _repository = repository,
        super(const VehicleState());

  Future<void> loadVehicles({
    String? query,
    String? statusFilter,
    bool clearStatusFilter = false,
    String? typeFilter,
    bool clearTypeFilter = false,
    String? sortBy,
    String? sortDir,
    int? page,
    int? size,
  }) async {
    final nextState = state.copyWith(
      status: VehicleLoadStatus.loading,
      query: query,
      statusFilter: statusFilter,
      clearStatusFilter: clearStatusFilter,
      typeFilter: typeFilter,
      clearTypeFilter: clearTypeFilter,
      sortBy: sortBy,
      sortDir: sortDir,
      page: page,
      size: size,
      clearError: true,
    );
    emit(nextState);

    try {
      final result = await _repository.getVehicles(
        query: nextState.query,
        status: nextState.statusFilter,
        type: nextState.typeFilter,
        page: nextState.page,
        size: nextState.size,
        sortBy: nextState.sortBy,
        sortDir: nextState.sortDir,
      );
      emit(nextState.copyWith(
        status: VehicleLoadStatus.loaded,
        vehicles: result.content,
        page: result.page,
        size: result.size,
        totalElements: result.totalElements,
        totalPages: result.totalPages,
        first: result.first,
        last: result.last,
      ));
    } catch (error) {
      emit(nextState.copyWith(
        status: VehicleLoadStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<bool> saveVehicle(Vehicle vehicle) async {
    emit(state.copyWith(status: VehicleLoadStatus.saving, clearError: true));
    try {
      if (vehicle.id == null) {
        await _repository.addVehicle(vehicle);
      } else {
        await _repository.updateVehicle(vehicle);
      }
      await loadVehicles();
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: VehicleLoadStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
      return false;
    }
  }

  Future<bool> updateStatus(int vehicleId, String newStatus) async {
    emit(state.copyWith(status: VehicleLoadStatus.saving, clearError: true));
    try {
      await _repository.updateVehicleStatus(vehicleId, newStatus);
      await loadVehicles();
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: VehicleLoadStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
      return false;
    }
  }

  Future<bool> assignDriver(int vehicleId, int? driverId) async {
    emit(state.copyWith(status: VehicleLoadStatus.saving, clearError: true));
    try {
      await _repository.assignDriver(vehicleId, driverId);
      await loadVehicles();
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: VehicleLoadStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
      return false;
    }
  }

  Future<bool> deleteVehicle(int id) async {
    emit(state.copyWith(status: VehicleLoadStatus.saving, clearError: true));
    try {
      await _repository.deleteVehicle(id);
      await loadVehicles();
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: VehicleLoadStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
      return false;
    }
  }
}
