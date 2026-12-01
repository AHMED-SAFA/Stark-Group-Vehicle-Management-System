package com.starkgroup.vms.service;

import com.starkgroup.vms.dto.response.DashboardSummaryResponse;
import com.starkgroup.vms.dto.response.MaintenanceResponse;
import com.starkgroup.vms.dto.response.VehicleDocumentResponse;
import com.starkgroup.vms.enums.DriverStatus;
import com.starkgroup.vms.enums.VehicleStatus;
import com.starkgroup.vms.mapper.MaintenanceMapper;
import com.starkgroup.vms.mapper.VehicleDocumentMapper;
import com.starkgroup.vms.repository.DriverRepository;
import com.starkgroup.vms.repository.MaintenanceRecordRepository;
import com.starkgroup.vms.repository.VehicleDocumentRepository;
import com.starkgroup.vms.repository.VehicleRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class DashboardServiceImpl implements DashboardService {

    private final VehicleRepository vehicleRepository;
    private final DriverRepository driverRepository;
    private final VehicleDocumentRepository documentRepository;
    private final MaintenanceRecordRepository maintenanceRepository;
    private final VehicleDocumentMapper documentMapper;
    private final MaintenanceMapper maintenanceMapper;

    @Value("${app.document.expiring-soon-days:30}")
    private int expiringSoonDays = 30;

    @Override
    public DashboardSummaryResponse getDashboardSummary() {
        LocalDate today = LocalDate.now();
        LocalDate threshold = today.plusDays(expiringSoonDays);
        LocalDate monthStart = today.withDayOfMonth(1);
        LocalDate monthEnd = today.withDayOfMonth(today.lengthOfMonth());

        long totalVehicles = vehicleRepository.count();
        long activeVehicles = vehicleRepository.countByStatus(VehicleStatus.ACTIVE);
        long inactiveVehicles = vehicleRepository.countByStatus(VehicleStatus.INACTIVE);
        long maintenanceVehicles = vehicleRepository.countByStatus(VehicleStatus.MAINTENANCE);

        long totalDrivers = driverRepository.count();
        long activeDrivers = driverRepository.countByStatus(DriverStatus.ACTIVE);
        long assignedVehicles = vehicleRepository.countByDriverIsNotNull();

        long totalDocuments = documentRepository.count();
        long expiredDocuments = documentRepository.countByExpiryDateBefore(today);
        long expiringSoonDocuments = documentRepository.countByExpiryDateBetween(today, threshold);
        long validDocuments = documentRepository.countByExpiryDateAfter(threshold);

        List<VehicleDocumentResponse> documentAlerts = documentRepository.findAlertDocuments(threshold).stream()
                .limit(10)
                .map(documentMapper::toResponse)
                .toList();

        long totalMaintenanceRecords = maintenanceRepository.count();
        BigDecimal totalMaintenanceCost = maintenanceRepository.sumTotalCost();
        BigDecimal currentMonthMaintenanceCost = maintenanceRepository.sumCostBetween(monthStart, monthEnd);

        List<MaintenanceResponse> recentMaintenance = maintenanceRepository.findAllWithVehicleOrderByDateDesc().stream()
                .limit(5)
                .map(maintenanceMapper::toResponse)
                .toList();

        return DashboardSummaryResponse.builder()
                .totalVehicles(totalVehicles)
                .activeVehicles(activeVehicles)
                .inactiveVehicles(inactiveVehicles)
                .maintenanceVehicles(maintenanceVehicles)
                .totalDrivers(totalDrivers)
                .activeDrivers(activeDrivers)
                .assignedVehicles(assignedVehicles)
                .totalDocuments(totalDocuments)
                .expiredDocuments(expiredDocuments)
                .expiringSoonDocuments(expiringSoonDocuments)
                .validDocuments(validDocuments)
                .documentAlerts(documentAlerts)
                .totalMaintenanceRecords(totalMaintenanceRecords)
                .totalMaintenanceCost(totalMaintenanceCost != null ? totalMaintenanceCost : BigDecimal.ZERO)
                .currentMonthMaintenanceCost(
                        currentMonthMaintenanceCost != null ? currentMonthMaintenanceCost : BigDecimal.ZERO
                )
                .recentMaintenance(recentMaintenance)
                .build();
    }
}
