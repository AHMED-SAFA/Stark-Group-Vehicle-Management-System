import '../../domain/entities/maintenance_record.dart';

class MaintenanceRecordModel extends MaintenanceRecord {
  const MaintenanceRecordModel({
    super.id,
    required super.vehicleId,
    super.vehicleNumber,
    required super.maintenanceDate,
    required super.maintenanceType,
    required super.cost,
    required super.workshopVendor,
    super.odometerReading,
    super.notes,
    super.createdAt,
  });

  factory MaintenanceRecordModel.fromJson(Map<String, dynamic> json) {
    return MaintenanceRecordModel(
      id: (json['id'] as num?)?.toInt(),
      vehicleId: (json['vehicleId'] as num?)?.toInt() ?? 0,
      vehicleNumber: json['vehicleNumber'] as String?,
      maintenanceDate: DateTime.tryParse(
            json['maintenanceDate'] as String? ?? '',
          ) ??
          DateTime.now(),
      maintenanceType: json['maintenanceType'] as String? ?? 'ROUTINE_SERVICE',
      cost: (json['cost'] as num?)?.toDouble() ?? 0.0,
      workshopVendor: json['workshopVendor'] as String? ?? '',
      odometerReading: (json['odometerReading'] as num?)?.toInt(),
      notes: json['notes'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'maintenanceDate': maintenanceDate.toIso8601String().split('T').first,
      'maintenanceType': maintenanceType,
      'cost': cost,
      'workshopVendor': workshopVendor,
      'odometerReading': odometerReading,
      'notes': notes,
    };
  }

  factory MaintenanceRecordModel.fromEntity(MaintenanceRecord entity) {
    return MaintenanceRecordModel(
      id: entity.id,
      vehicleId: entity.vehicleId,
      vehicleNumber: entity.vehicleNumber,
      maintenanceDate: entity.maintenanceDate,
      maintenanceType: entity.maintenanceType,
      cost: entity.cost,
      workshopVendor: entity.workshopVendor,
      odometerReading: entity.odometerReading,
      notes: entity.notes,
      createdAt: entity.createdAt,
    );
  }
}
