package com.starkgroup.vms.dto.response;

import com.starkgroup.vms.enums.DocumentExpiryStatus;
import com.starkgroup.vms.enums.DocumentType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VehicleDocumentResponse {

    private Long id;
    private Long vehicleId;
    private String vehicleNumber;
    private DocumentType documentType;
    private String documentNumber;
    private String title;
    private LocalDate issueDate;
    private LocalDate expiryDate;
    private DocumentExpiryStatus expiryStatus;
    private Long daysUntilExpiry;
    private String fileName;
    private String contentType;
    private Long fileSize;
    private String downloadUrl;
    private String notes;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
