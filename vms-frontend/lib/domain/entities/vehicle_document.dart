import 'package:equatable/equatable.dart';

class VehicleDocument extends Equatable {
  final int id;
  final int vehicleId;
  final String? vehicleNumber;
  final String documentType;
  final String? documentNumber;
  final String? title;
  final DateTime? issueDate;
  final DateTime? expiryDate;
  final String expiryStatus; // VALID, EXPIRING_SOON, EXPIRED, NO_EXPIRY
  final int? daysUntilExpiry;
  final String fileName;
  final String? contentType;
  final int? fileSize;
  final String downloadUrl;
  final String? notes;
  final DateTime? createdAt;

  const VehicleDocument({
    required this.id,
    required this.vehicleId,
    this.vehicleNumber,
    required this.documentType,
    this.documentNumber,
    this.title,
    this.issueDate,
    this.expiryDate,
    required this.expiryStatus,
    this.daysUntilExpiry,
    required this.fileName,
    this.contentType,
    this.fileSize,
    required this.downloadUrl,
    this.notes,
    this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        vehicleId,
        vehicleNumber,
        documentType,
        documentNumber,
        title,
        issueDate,
        expiryDate,
        expiryStatus,
        daysUntilExpiry,
        fileName,
        contentType,
        fileSize,
        downloadUrl,
        notes,
        createdAt,
      ];
}
