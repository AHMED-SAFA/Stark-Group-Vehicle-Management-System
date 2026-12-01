import 'package:equatable/equatable.dart';

class Driver extends Equatable {
  final int? id;
  final String fullName;
  final String licenseNumber;
  final String phone;
  final String? email;
  final DateTime? licenseExpiryDate;
  final String? address;
  final String status; // ACTIVE, INACTIVE, ON_LEAVE
  final int assignedVehicleCount;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Driver({
    this.id,
    required this.fullName,
    required this.licenseNumber,
    required this.phone,
    this.email,
    this.licenseExpiryDate,
    this.address,
    required this.status,
    this.assignedVehicleCount = 0,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        fullName,
        licenseNumber,
        phone,
        email,
        licenseExpiryDate,
        address,
        status,
        assignedVehicleCount,
        createdAt,
        updatedAt,
      ];
}
