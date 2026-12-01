import 'package:equatable/equatable.dart';

class Vehicle extends Equatable {
  final int? id;
  final String vehicleNumber;
  final String brand;
  final String model;
  final String type; // CAR, TRUCK, BIKE, SUV, VAN
  final String color;
  final int year;
  final String ownerName;
  final String status; // ACTIVE, INACTIVE, MAINTENANCE
  final DateTime registrationDate;
  final int? driverId;
  final String? driverName;
  final String? driverLicenseNumber;
  final String? driverPhone;
  final int expiredDocumentsCount;
  final int expiringSoonDocumentsCount;
  final int maintenanceCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Vehicle({
    this.id,
    required this.vehicleNumber,
    required this.brand,
    required this.model,
    required this.type,
    required this.color,
    required this.year,
    required this.ownerName,
    required this.status,
    required this.registrationDate,
    this.driverId,
    this.driverName,
    this.driverLicenseNumber,
    this.driverPhone,
    this.expiredDocumentsCount = 0,
    this.expiringSoonDocumentsCount = 0,
    this.maintenanceCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  Vehicle copyWith({
    int? id,
    String? vehicleNumber,
    String? brand,
    String? model,
    String? type,
    String? color,
    int? year,
    String? ownerName,
    String? status,
    DateTime? registrationDate,
    int? driverId,
    bool clearDriver = false,
    String? driverName,
    String? driverLicenseNumber,
    String? driverPhone,
    int? expiredDocumentsCount,
    int? expiringSoonDocumentsCount,
    int? maintenanceCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Vehicle(
      id: id ?? this.id,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      type: type ?? this.type,
      color: color ?? this.color,
      year: year ?? this.year,
      ownerName: ownerName ?? this.ownerName,
      status: status ?? this.status,
      registrationDate: registrationDate ?? this.registrationDate,
      driverId: clearDriver ? null : (driverId ?? this.driverId),
      driverName: clearDriver ? null : (driverName ?? this.driverName),
      driverLicenseNumber: clearDriver
          ? null
          : (driverLicenseNumber ?? this.driverLicenseNumber),
      driverPhone: clearDriver ? null : (driverPhone ?? this.driverPhone),
      expiredDocumentsCount:
          expiredDocumentsCount ?? this.expiredDocumentsCount,
      expiringSoonDocumentsCount:
          expiringSoonDocumentsCount ?? this.expiringSoonDocumentsCount,
      maintenanceCount: maintenanceCount ?? this.maintenanceCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        vehicleNumber,
        brand,
        model,
        type,
        color,
        year,
        ownerName,
        status,
        registrationDate,
        driverId,
        driverName,
        driverLicenseNumber,
        driverPhone,
        expiredDocumentsCount,
        expiringSoonDocumentsCount,
        maintenanceCount,
        createdAt,
        updatedAt,
      ];
}
