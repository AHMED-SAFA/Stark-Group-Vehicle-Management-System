package com.starkgroup.vms.mapper;

import com.starkgroup.vms.dto.request.MaintenanceRequest;
import com.starkgroup.vms.dto.response.MaintenanceResponse;
import com.starkgroup.vms.entity.MaintenanceRecord;
import com.starkgroup.vms.entity.Vehicle;
import org.springframework.stereotype.Component;

@Component
public class MaintenanceMapper {

    public MaintenanceRecord toEntity(MaintenanceRequest request, Vehicle vehicle) {
        if (request == null) {
            return null;
        }

        return MaintenanceRecord.builder()
                .vehicle(vehicle)
                .maintenanceDate(request.getMaintenanceDate())
                .maintenanceType(request.getMaintenanceType())
                .cost(request.getCost())
                .workshopVendor(request.getWorkshopVendor().trim())
                .odometerReading(request.getOdometerReading())
                .notes(trimToNull(request.getNotes()))
                .build();
    }

    public MaintenanceResponse toResponse(MaintenanceRecord entity) {
        if (entity == null) {
            return null;
        }

        Long vehicleId = entity.getVehicle() != null ? entity.getVehicle().getId() : null;
        String vehicleNumber = entity.getVehicle() != null ? entity.getVehicle().getVehicleNumber() : null;

        return MaintenanceResponse.builder()
                .id(entity.getId())
                .vehicleId(vehicleId)
                .vehicleNumber(vehicleNumber)
                .maintenanceDate(entity.getMaintenanceDate())
                .maintenanceType(entity.getMaintenanceType())
                .cost(entity.getCost())
                .workshopVendor(entity.getWorkshopVendor())
                .odometerReading(entity.getOdometerReading())
                .notes(entity.getNotes())
                .createdAt(entity.getCreatedAt())
                .updatedAt(entity.getUpdatedAt())
                .build();
    }

    public void updateEntityFromRequest(MaintenanceRecord entity, MaintenanceRequest request) {
        if (entity == null || request == null) {
            return;
        }

        entity.setMaintenanceDate(request.getMaintenanceDate());
        entity.setMaintenanceType(request.getMaintenanceType());
        entity.setCost(request.getCost());
        entity.setWorkshopVendor(request.getWorkshopVendor().trim());
        entity.setOdometerReading(request.getOdometerReading());
        entity.setNotes(trimToNull(request.getNotes()));
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
