package com.starkgroup.vms.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class DashboardSummaryResponse {

    // Vehicle statistics
    private long totalVehicles;
    private long activeVehicles;
    private long inactiveVehicles;
    private long maintenanceVehicles;

    // Driver statistics
    private long totalDrivers;
    private long activeDrivers;
    private long assignedVehicles;

    // Document expiry statistics
    private long totalDocuments;
    private long expiredDocuments;
    private long expiringSoonDocuments;
    private long validDocuments;
    private List<VehicleDocumentResponse> documentAlerts;

    // Maintenance statistics
    private long totalMaintenanceRecords;
    private BigDecimal totalMaintenanceCost;
    private BigDecimal currentMonthMaintenanceCost;
    private List<MaintenanceResponse> recentMaintenance;
}
