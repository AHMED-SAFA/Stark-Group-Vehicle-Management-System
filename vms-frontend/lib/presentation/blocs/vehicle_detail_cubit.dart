import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/maintenance_record.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/entities/vehicle_document.dart';
import '../../domain/repositories/vehicle_repository.dart';

enum DetailStatus { initial, loading, loaded, saving, failure }

class VehicleDetailState {
  final DetailStatus status;
  final Vehicle? vehicle;
  final List<VehicleDocument> documents;
  final List<MaintenanceRecord> maintenanceHistory;
  final String? errorMessage;

  const VehicleDetailState({
    this.status = DetailStatus.initial,
    this.vehicle,
    this.documents = const [],
    this.maintenanceHistory = const [],
    this.errorMessage,
  });

  double get totalMaintenanceCost =>
      maintenanceHistory.fold(0.0, (sum, r) => sum + r.cost);

  VehicleDetailState copyWith({
    DetailStatus? status,
    Vehicle? vehicle,
    List<VehicleDocument>? documents,
    List<MaintenanceRecord>? maintenanceHistory,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VehicleDetailState(
      status: status ?? this.status,
      vehicle: vehicle ?? this.vehicle,
      documents: documents ?? this.documents,
      maintenanceHistory: maintenanceHistory ?? this.maintenanceHistory,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class VehicleDetailCubit extends Cubit<VehicleDetailState> {
  final VehicleRepository _repository;

  VehicleDetailCubit({required VehicleRepository repository})
      : _repository = repository,
        super(const VehicleDetailState());

  Future<void> loadDetails(int vehicleId) async {
    emit(state.copyWith(status: DetailStatus.loading, clearError: true));
    try {
      final results = await Future.wait([
        _repository.getVehicleById(vehicleId),
        _repository.getDocuments(vehicleId),
        _repository.getMaintenanceHistory(vehicleId),
      ]);
      emit(state.copyWith(
        status: DetailStatus.loaded,
        vehicle: results[0] as Vehicle,
        documents: results[1] as List<VehicleDocument>,
        maintenanceHistory: results[2] as List<MaintenanceRecord>,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: DetailStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
    }
  }

  Future<bool> uploadDocument({
    required int vehicleId,
    required String documentType,
    String? documentNumber,
    String? title,
    DateTime? issueDate,
    DateTime? expiryDate,
    String? notes,
    required String fileName,
    required Uint8List fileBytes,
  }) async {
    emit(state.copyWith(status: DetailStatus.saving, clearError: true));
    try {
      await _repository.uploadDocument(
        vehicleId: vehicleId,
        documentType: documentType,
        documentNumber: documentNumber,
        title: title,
        issueDate: issueDate,
        expiryDate: expiryDate,
        notes: notes,
        fileName: fileName,
        fileBytes: fileBytes,
      );
      await loadDetails(vehicleId);
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: DetailStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
      return false;
    }
  }

  Future<Uint8List?> downloadDocumentBytes(int documentId) async {
    try {
      return await _repository.downloadDocumentBytes(documentId);
    } catch (error) {
      emit(state.copyWith(
        status: DetailStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
      return null;
    }
  }

  Future<bool> deleteDocument(int vehicleId, int documentId) async {
    emit(state.copyWith(status: DetailStatus.saving, clearError: true));
    try {
      await _repository.deleteDocument(documentId);
      await loadDetails(vehicleId);
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: DetailStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
      return false;
    }
  }

  Future<bool> saveMaintenance(
    int vehicleId,
    MaintenanceRecord record,
  ) async {
    emit(state.copyWith(status: DetailStatus.saving, clearError: true));
    try {
      if (record.id == null) {
        await _repository.addMaintenanceRecord(vehicleId, record);
      } else {
        await _repository.updateMaintenanceRecord(record.id!, record);
      }
      await loadDetails(vehicleId);
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: DetailStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
      return false;
    }
  }

  Future<bool> deleteMaintenance(int vehicleId, int recordId) async {
    emit(state.copyWith(status: DetailStatus.saving, clearError: true));
    try {
      await _repository.deleteMaintenanceRecord(recordId);
      await loadDetails(vehicleId);
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: DetailStatus.failure,
        errorMessage: error.toString().replaceFirst('Exception: ', ''),
      ));
      return false;
    }
  }
}
