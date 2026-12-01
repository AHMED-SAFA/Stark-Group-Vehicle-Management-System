package com.starkgroup.vms.mapper;

import com.starkgroup.vms.dto.response.VehicleDocumentResponse;
import com.starkgroup.vms.entity.VehicleDocument;
import com.starkgroup.vms.enums.DocumentExpiryStatus;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

@Component
public class VehicleDocumentMapper {

    private final int expiringSoonDays;

    public VehicleDocumentMapper(@Value("${app.document.expiring-soon-days:30}") int expiringSoonDays) {
        this.expiringSoonDays = expiringSoonDays;
    }

    public VehicleDocumentResponse toResponse(VehicleDocument entity) {
        if (entity == null) {
            return null;
        }

        LocalDate today = LocalDate.now();
        LocalDate expiryDate = entity.getExpiryDate();
        DocumentExpiryStatus expiryStatus;
        Long daysUntilExpiry = null;

        if (expiryDate == null) {
            expiryStatus = DocumentExpiryStatus.NO_EXPIRY;
        } else {
            daysUntilExpiry = ChronoUnit.DAYS.between(today, expiryDate);
            if (daysUntilExpiry < 0) {
                expiryStatus = DocumentExpiryStatus.EXPIRED;
            } else if (daysUntilExpiry <= expiringSoonDays) {
                expiryStatus = DocumentExpiryStatus.EXPIRING_SOON;
            } else {
                expiryStatus = DocumentExpiryStatus.VALID;
            }
        }

        Long vehicleId = entity.getVehicle() != null ? entity.getVehicle().getId() : null;
        String vehicleNumber = entity.getVehicle() != null ? entity.getVehicle().getVehicleNumber() : null;

        return VehicleDocumentResponse.builder()
                .id(entity.getId())
                .vehicleId(vehicleId)
                .vehicleNumber(vehicleNumber)
                .documentType(entity.getDocumentType())
                .documentNumber(entity.getDocumentNumber())
                .title(entity.getTitle())
                .issueDate(entity.getIssueDate())
                .expiryDate(expiryDate)
                .expiryStatus(expiryStatus)
                .daysUntilExpiry(daysUntilExpiry)
                .fileName(entity.getFileName())
                .contentType(entity.getContentType())
                .fileSize(entity.getFileSize())
                .downloadUrl("/api/documents/" + entity.getId() + "/download")
                .notes(entity.getNotes())
                .createdAt(entity.getCreatedAt())
                .updatedAt(entity.getUpdatedAt())
                .build();
    }
}
