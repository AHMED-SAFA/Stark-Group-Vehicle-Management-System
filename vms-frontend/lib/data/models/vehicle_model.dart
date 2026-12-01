import '../../domain/entities/vehicle.dart';

class VehicleModel extends Vehicle {
  const VehicleModel({
    super.id,
    required super.vehicleNumber,
    required super.brand,
    required super.model,
    required super.type,
    required super.color,
    required super.year,
    required super.ownerName,
    required super.status,
    required super.registrationDate,
    super.driverId,
    super.driverName,
    super.driverLicenseNumber,
    super.driverPhone,
    super.expiredDocumentsCount = 0,
    super.expiringSoonDocumentsCount = 0,
    super.maintenanceCount = 0,
    super.createdAt,
    super.updatedAt,
  });

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: json['id'] as int?,
      vehicleNumber: json['vehicleNumber'] as String? ?? '',
      brand: json['brand'] as String? ?? '',
      model: json['model'] as String? ?? '',
      type: json['type'] as String? ?? 'CAR',
      color: json['color'] as String? ?? '',
      year: (json['year'] as num?)?.toInt() ?? 0,
      ownerName: json['ownerName'] as String? ?? '',
      status: json['status'] as String? ?? 'ACTIVE',
      registrationDate: DateTime.tryParse(
            json['registrationDate'] as String? ?? '',
          ) ??
          DateTime.now(),
      driverId: (json['driverId'] as num?)?.toInt(),
      driverName: json['driverName'] as String?,
      driverLicenseNumber: json['driverLicenseNumber'] as String?,
      driverPhone: json['driverPhone'] as String?,
      expiredDocumentsCount:
          (json['expiredDocumentsCount'] as num?)?.toInt() ?? 0,
      expiringSoonDocumentsCount:
          (json['expiringSoonDocumentsCount'] as num?)?.toInt() ?? 0,
      maintenanceCount: (json['maintenanceCount'] as num?)?.toInt() ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'vehicleNumber': vehicleNumber,
      'brand': brand,
      'model': model,
      'type': type,
      'color': color,
      'year': year,
      'ownerName': ownerName,
      'status': status,
      'registrationDate': registrationDate.toIso8601String().split('T').first,
      'driverId': driverId,
    };
  }

  factory VehicleModel.fromEntity(Vehicle entity) {
    return VehicleModel(
      id: entity.id,
      vehicleNumber: entity.vehicleNumber,
      brand: entity.brand,
      model: entity.model,
      type: entity.type,
      color: entity.color,
      year: entity.year,
      ownerName: entity.ownerName,
      status: entity.status,
      registrationDate: entity.registrationDate,
      driverId: entity.driverId,
      driverName: entity.driverName,
      driverLicenseNumber: entity.driverLicenseNumber,
      driverPhone: entity.driverPhone,
      expiredDocumentsCount: entity.expiredDocumentsCount,
      expiringSoonDocumentsCount: entity.expiringSoonDocumentsCount,
      maintenanceCount: entity.maintenanceCount,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
