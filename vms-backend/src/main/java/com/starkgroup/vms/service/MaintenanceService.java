package com.starkgroup.vms.service;

import com.starkgroup.vms.dto.request.MaintenanceRequest;
import com.starkgroup.vms.dto.response.MaintenanceResponse;

import java.util.List;

public interface MaintenanceService {

    List<MaintenanceResponse> getMaintenanceHistory(Long vehicleId);

    MaintenanceResponse addMaintenanceRecord(Long vehicleId, MaintenanceRequest request);

    MaintenanceResponse updateMaintenanceRecord(Long id, MaintenanceRequest request);

    void deleteMaintenanceRecord(Long id);
}
