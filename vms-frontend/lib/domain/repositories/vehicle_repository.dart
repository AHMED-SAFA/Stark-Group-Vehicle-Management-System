import 'dart:typed_data';

import '../entities/maintenance_record.dart';
import '../entities/paged_result.dart';
import '../entities/vehicle.dart';
import '../entities/vehicle_document.dart';

abstract class VehicleRepository {
  Future<PagedResult<Vehicle>> getVehicles({
    String query = '',
    String? status,
    String? type,
    int? driverId,
    int page = 0,
    int size = 10,
    String sortBy = 'id',
    String sortDir = 'desc',
  });

  Future<Vehicle> getVehicleById(int id);
  Future<Vehicle> addVehicle(Vehicle vehicle);
  Future<Vehicle> updateVehicle(Vehicle vehicle);
  Future<Vehicle> updateVehicleStatus(int id, String status);
  Future<Vehicle> assignDriver(int vehicleId, int? driverId);
  Future<void> deleteVehicle(int id);
  Future<List<Vehicle>> searchVehicles(String query);

  // Documents
  Future<List<VehicleDocument>> getDocuments(int vehicleId);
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
  });
  Future<Uint8List> downloadDocumentBytes(int documentId);
  Future<void> deleteDocument(int documentId);

  // Maintenance
  Future<List<MaintenanceRecord>> getMaintenanceHistory(int vehicleId);
  Future<MaintenanceRecord> addMaintenanceRecord(
    int vehicleId,
    MaintenanceRecord record,
  );
  Future<MaintenanceRecord> updateMaintenanceRecord(
    int id,
    MaintenanceRecord record,
  );
  Future<void> deleteMaintenanceRecord(int id);
}
