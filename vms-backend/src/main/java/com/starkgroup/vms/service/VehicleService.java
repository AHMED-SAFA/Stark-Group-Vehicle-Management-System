package com.starkgroup.vms.service;

import com.starkgroup.vms.dto.request.VehicleRequest;
import com.starkgroup.vms.dto.response.PageResponse;
import com.starkgroup.vms.dto.response.VehicleResponse;
import com.starkgroup.vms.enums.VehicleStatus;
import com.starkgroup.vms.enums.VehicleType;

import java.util.List;

public interface VehicleService {

    VehicleResponse createVehicle(VehicleRequest request);

    List<VehicleResponse> getAllVehicles();

    PageResponse<VehicleResponse> getVehicles(
            String query,
            VehicleStatus status,
            VehicleType type,
            Long driverId,
            int page,
            int size,
            String sortBy,
            String sortDir);

    VehicleResponse getVehicleById(Long id);

    VehicleResponse updateVehicle(Long id, VehicleRequest request);

    VehicleResponse updateVehicleStatus(Long id, VehicleStatus status);

    VehicleResponse assignDriver(Long vehicleId, Long driverId);

    void deleteVehicle(Long id);

    List<VehicleResponse> searchVehicles(String query);
}
