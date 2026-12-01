import 'dart:typed_data';

import '../../domain/entities/maintenance_record.dart';
import '../../domain/entities/paged_result.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/entities/vehicle_document.dart';
import '../../domain/repositories/vehicle_repository.dart';
import '../datasources/vehicle_remote_datasource.dart';
import '../models/maintenance_record_model.dart';
import '../models/vehicle_model.dart';

class VehicleRepositoryImpl implements VehicleRepository {
  final VehicleRemoteDataSource _dataSource;

  VehicleRepositoryImpl({required VehicleRemoteDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<PagedResult<Vehicle>> getVehicles({
    String query = '',
    String? status,
    String? type,
    int? driverId,
    int page = 0,
    int size = 10,
    String sortBy = 'id',
    String sortDir = 'desc',
  }) =>
      _dataSource.getVehicles(
        query: query,
        status: status,
        type: type,
        driverId: driverId,
        page: page,
        size: size,
        sortBy: sortBy,
        sortDir: sortDir,
      );

  @override
  Future<Vehicle> getVehicleById(int id) => _dataSource.getVehicleById(id);

  @override
  Future<Vehicle> addVehicle(Vehicle vehicle) =>
      _dataSource.createVehicle(VehicleModel.fromEntity(vehicle));

  @override
  Future<Vehicle> updateVehicle(Vehicle vehicle) {
    final id = vehicle.id;
    if (id == null) {
      throw ArgumentError('A vehicle id is required for updates.');
    }
    return _dataSource.updateVehicle(id, VehicleModel.fromEntity(vehicle));
  }

  @override
  Future<Vehicle> updateVehicleStatus(int id, String status) =>
      _dataSource.updateVehicleStatus(id, status);

  @override
  Future<Vehicle> assignDriver(int vehicleId, int? driverId) =>
      _dataSource.assignDriver(vehicleId, driverId);

  @override
  Future<void> deleteVehicle(int id) => _dataSource.deleteVehicle(id);

  @override
  Future<List<Vehicle>> searchVehicles(String query) =>
      _dataSource.searchVehicles(query);

  @override
  Future<List<VehicleDocument>> getDocuments(int vehicleId) =>
      _dataSource.getDocuments(vehicleId);

  @override
  Future<VehicleDocument> uploadDocument({
    required int vehicleId,
    required String documentType,
    String? documentNumber,
    String? title,
    DateTime? issueDate,
    DateTime? expiryDate,
    String? notes,
    required String fileName,
    required Uint8List fileBytes,
  }) =>
      _dataSource.uploadDocument(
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

  @override
  Future<Uint8List> downloadDocumentBytes(int documentId) =>
      _dataSource.downloadDocumentBytes(documentId);

  @override
  Future<void> deleteDocument(int documentId) =>
      _dataSource.deleteDocument(documentId);

  @override
  Future<List<MaintenanceRecord>> getMaintenanceHistory(int vehicleId) =>
      _dataSource.getMaintenanceHistory(vehicleId);

  @override
  Future<MaintenanceRecord> addMaintenanceRecord(
    int vehicleId,
    MaintenanceRecord record,
  ) =>
      _dataSource.addMaintenanceRecord(
        vehicleId,
        MaintenanceRecordModel.fromEntity(record),
      );

  @override
  Future<MaintenanceRecord> updateMaintenanceRecord(
    int id,
    MaintenanceRecord record,
  ) =>
      _dataSource.updateMaintenanceRecord(
        id,
        MaintenanceRecordModel.fromEntity(record),
      );

  @override
  Future<void> deleteMaintenanceRecord(int id) =>
      _dataSource.deleteMaintenanceRecord(id);
}
