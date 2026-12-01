import 'maintenance_record.dart';
import 'vehicle_document.dart';

class DashboardSummary {
  final int totalVehicles;
  final int activeVehicles;
  final int inactiveVehicles;
  final int maintenanceVehicles;
  final int totalDrivers;
  final int activeDrivers;
  final int assignedVehicles;
  final int totalDocuments;
  final int expiredDocuments;
  final int expiringSoonDocuments;
  final int validDocuments;
  final List<VehicleDocument> documentAlerts;
  final int totalMaintenanceRecords;
  final double totalMaintenanceCost;
  final double currentMonthMaintenanceCost;
  final List<MaintenanceRecord> recentMaintenance;

  const DashboardSummary({
    required this.totalVehicles,
    required this.activeVehicles,
    required this.inactiveVehicles,
    required this.maintenanceVehicles,
    required this.totalDrivers,
    required this.activeDrivers,
    required this.assignedVehicles,
    required this.totalDocuments,
    required this.expiredDocuments,
    required this.expiringSoonDocuments,
    required this.validDocuments,
    required this.documentAlerts,
    required this.totalMaintenanceRecords,
    required this.totalMaintenanceCost,
    required this.currentMonthMaintenanceCost,
    required this.recentMaintenance,
  });
}
