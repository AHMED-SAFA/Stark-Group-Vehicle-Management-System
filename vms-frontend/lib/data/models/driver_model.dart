import '../../domain/entities/driver.dart';

class DriverModel extends Driver {
  const DriverModel({
    super.id,
    required super.fullName,
    required super.licenseNumber,
    required super.phone,
    super.email,
    super.licenseExpiryDate,
    super.address,
    required super.status,
    super.assignedVehicleCount = 0,
    super.createdAt,
    super.updatedAt,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) {
    return DriverModel(
      id: (json['id'] as num?)?.toInt(),
      fullName: json['fullName'] as String? ?? '',
      licenseNumber: json['licenseNumber'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String?,
      licenseExpiryDate: json['licenseExpiryDate'] != null
          ? DateTime.tryParse(json['licenseExpiryDate'] as String)
          : null,
      address: json['address'] as String?,
      status: json['status'] as String? ?? 'ACTIVE',
      assignedVehicleCount:
          (json['assignedVehicleCount'] as num?)?.toInt() ?? 0,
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
      'fullName': fullName,
      'licenseNumber': licenseNumber,
      'phone': phone,
      'email': email,
      'licenseExpiryDate':
          licenseExpiryDate?.toIso8601String().split('T').first,
      'address': address,
      'status': status,
    };
  }

  factory DriverModel.fromEntity(Driver entity) {
    return DriverModel(
      id: entity.id,
      fullName: entity.fullName,
      licenseNumber: entity.licenseNumber,
      phone: entity.phone,
      email: entity.email,
      licenseExpiryDate: entity.licenseExpiryDate,
      address: entity.address,
      status: entity.status,
      assignedVehicleCount: entity.assignedVehicleCount,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
