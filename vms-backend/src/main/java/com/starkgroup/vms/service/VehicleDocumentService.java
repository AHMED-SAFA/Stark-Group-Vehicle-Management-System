package com.starkgroup.vms.service;

import com.starkgroup.vms.dto.response.VehicleDocumentResponse;
import com.starkgroup.vms.enums.DocumentType;
import org.springframework.core.io.Resource;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDate;
import java.util.List;

public interface VehicleDocumentService {

    List<VehicleDocumentResponse> getDocumentsByVehicle(Long vehicleId);

    VehicleDocumentResponse uploadDocument(
            Long vehicleId,
            DocumentType documentType,
            String documentNumber,
            String title,
            LocalDate issueDate,
            LocalDate expiryDate,
            String notes,
            MultipartFile file);

    DocumentDownload getDocumentForDownload(Long documentId);

    void deleteDocument(Long documentId);

    record DocumentDownload(Resource resource, String fileName, String contentType) {
    }
}
