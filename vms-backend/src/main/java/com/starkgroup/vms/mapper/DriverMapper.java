package com.starkgroup.vms.mapper;

import com.starkgroup.vms.dto.request.DriverRequest;
import com.starkgroup.vms.dto.response.DriverResponse;
import com.starkgroup.vms.entity.Driver;
import org.springframework.stereotype.Component;

@Component
public class DriverMapper {

    public Driver toEntity(DriverRequest request) {
        if (request == null) {
            return null;
        }

        return Driver.builder()
                .fullName(request.getFullName().trim())
                .licenseNumber(request.getLicenseNumber().trim().toUpperCase())
                .phone(request.getPhone().trim())
                .email(trimToNull(request.getEmail()))
                .licenseExpiryDate(request.getLicenseExpiryDate())
                .address(trimToNull(request.getAddress()))
                .status(request.getStatus())
                .build();
    }

    public DriverResponse toResponse(Driver entity, long assignedVehicleCount) {
        if (entity == null) {
            return null;
        }

        return DriverResponse.builder()
                .id(entity.getId())
                .fullName(entity.getFullName())
                .licenseNumber(entity.getLicenseNumber())
                .phone(entity.getPhone())
                .email(entity.getEmail())
                .licenseExpiryDate(entity.getLicenseExpiryDate())
                .address(entity.getAddress())
                .status(entity.getStatus())
                .assignedVehicleCount(assignedVehicleCount)
                .createdAt(entity.getCreatedAt())
                .updatedAt(entity.getUpdatedAt())
                .build();
    }

    public void updateEntityFromRequest(Driver entity, DriverRequest request) {
        if (entity == null || request == null) {
            return;
        }

        entity.setFullName(request.getFullName().trim());
        entity.setLicenseNumber(request.getLicenseNumber().trim().toUpperCase());
        entity.setPhone(request.getPhone().trim());
        entity.setEmail(trimToNull(request.getEmail()));
        entity.setLicenseExpiryDate(request.getLicenseExpiryDate());
        entity.setAddress(trimToNull(request.getAddress()));
        entity.setStatus(request.getStatus());
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
