import '../../domain/entities/vehicle_document.dart';

class VehicleDocumentModel extends VehicleDocument {
  const VehicleDocumentModel({
    required super.id,
    required super.vehicleId,
    super.vehicleNumber,
    required super.documentType,
    super.documentNumber,
    super.title,
    super.issueDate,
    super.expiryDate,
    required super.expiryStatus,
    super.daysUntilExpiry,
    required super.fileName,
    super.contentType,
    super.fileSize,
    required super.downloadUrl,
    super.notes,
    super.createdAt,
  });

  factory VehicleDocumentModel.fromJson(Map<String, dynamic> json) {
    return VehicleDocumentModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      vehicleId: (json['vehicleId'] as num?)?.toInt() ?? 0,
      vehicleNumber: json['vehicleNumber'] as String?,
      documentType: json['documentType'] as String? ?? 'OTHER',
      documentNumber: json['documentNumber'] as String?,
      title: json['title'] as String?,
      issueDate: json['issueDate'] != null
          ? DateTime.tryParse(json['issueDate'] as String)
          : null,
      expiryDate: json['expiryDate'] != null
          ? DateTime.tryParse(json['expiryDate'] as String)
          : null,
      expiryStatus: json['expiryStatus'] as String? ?? 'NO_EXPIRY',
      daysUntilExpiry: (json['daysUntilExpiry'] as num?)?.toInt(),
      fileName: json['fileName'] as String? ?? 'document',
      contentType: json['contentType'] as String?,
      fileSize: (json['fileSize'] as num?)?.toInt(),
      downloadUrl: json['downloadUrl'] as String? ?? '',
      notes: json['notes'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}
