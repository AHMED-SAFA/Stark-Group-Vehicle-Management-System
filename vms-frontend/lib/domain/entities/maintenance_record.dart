import 'package:equatable/equatable.dart';

class MaintenanceRecord extends Equatable {
  final int? id;
  final int vehicleId;
  final String? vehicleNumber;
  final DateTime maintenanceDate;
  final String maintenanceType;
  final double cost;
  final String workshopVendor;
  final int? odometerReading;
  final String? notes;
  final DateTime? createdAt;

  const MaintenanceRecord({
    this.id,
    required this.vehicleId,
    this.vehicleNumber,
    required this.maintenanceDate,
    required this.maintenanceType,
    required this.cost,
    required this.workshopVendor,
    this.odometerReading,
    this.notes,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        vehicleId,
        vehicleNumber,
        maintenanceDate,
        maintenanceType,
        cost,
        workshopVendor,
        odometerReading,
        notes,
        createdAt,
      ];
}
