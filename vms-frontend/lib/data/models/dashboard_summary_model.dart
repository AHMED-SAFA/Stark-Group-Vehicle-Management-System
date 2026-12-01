import '../../domain/entities/dashboard_summary.dart';
import 'maintenance_record_model.dart';
import 'vehicle_document_model.dart';

class DashboardSummaryModel extends DashboardSummary {
  const DashboardSummaryModel({
    required super.totalVehicles,
    required super.activeVehicles,
    required super.inactiveVehicles,
    required super.maintenanceVehicles,
    required super.totalDrivers,
    required super.activeDrivers,
    required super.assignedVehicles,
    required super.totalDocuments,
    required super.expiredDocuments,
    required super.expiringSoonDocuments,
    required super.validDocuments,
    required super.documentAlerts,
    required super.totalMaintenanceRecords,
    required super.totalMaintenanceCost,
    required super.currentMonthMaintenanceCost,
    required super.recentMaintenance,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    final alertsJson = json['documentAlerts'] as List<dynamic>? ?? const [];
    final maintJson = json['recentMaintenance'] as List<dynamic>? ?? const [];

    return DashboardSummaryModel(
      totalVehicles: (json['totalVehicles'] as num?)?.toInt() ?? 0,
      activeVehicles: (json['activeVehicles'] as num?)?.toInt() ?? 0,
      inactiveVehicles: (json['inactiveVehicles'] as num?)?.toInt() ?? 0,
      maintenanceVehicles: (json['maintenanceVehicles'] as num?)?.toInt() ?? 0,
      totalDrivers: (json['totalDrivers'] as num?)?.toInt() ?? 0,
      activeDrivers: (json['activeDrivers'] as num?)?.toInt() ?? 0,
      assignedVehicles: (json['assignedVehicles'] as num?)?.toInt() ?? 0,
      totalDocuments: (json['totalDocuments'] as num?)?.toInt() ?? 0,
      expiredDocuments: (json['expiredDocuments'] as num?)?.toInt() ?? 0,
      expiringSoonDocuments:
          (json['expiringSoonDocuments'] as num?)?.toInt() ?? 0,
      validDocuments: (json['validDocuments'] as num?)?.toInt() ?? 0,
      documentAlerts: alertsJson
          .map((e) => VehicleDocumentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      totalMaintenanceRecords:
          (json['totalMaintenanceRecords'] as num?)?.toInt() ?? 0,
      totalMaintenanceCost:
          (json['totalMaintenanceCost'] as num?)?.toDouble() ?? 0.0,
      currentMonthMaintenanceCost:
          (json['currentMonthMaintenanceCost'] as num?)?.toDouble() ?? 0.0,
      recentMaintenance: maintJson
          .map((e) =>
              MaintenanceRecordModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
