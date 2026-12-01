package com.starkgroup.vms.service;

import com.starkgroup.vms.dto.response.VehicleDocumentResponse;
import com.starkgroup.vms.entity.Vehicle;
import com.starkgroup.vms.entity.VehicleDocument;
import com.starkgroup.vms.enums.DocumentType;
import com.starkgroup.vms.exception.ResourceNotFoundException;
import com.starkgroup.vms.mapper.VehicleDocumentMapper;
import com.starkgroup.vms.repository.VehicleDocumentRepository;
import com.starkgroup.vms.repository.VehicleRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.core.io.Resource;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDate;
import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class VehicleDocumentServiceImpl implements VehicleDocumentService {

    private final VehicleRepository vehicleRepository;
    private final VehicleDocumentRepository documentRepository;
    private final FileStorageService fileStorageService;
    private final VehicleDocumentMapper documentMapper;

    @Override
    public List<VehicleDocumentResponse> getDocumentsByVehicle(Long vehicleId) {
        if (!vehicleRepository.existsById(vehicleId)) {
            throw new ResourceNotFoundException("Vehicle", "id", vehicleId);
        }
        return documentRepository.findByVehicleIdOrderByExpiryDateAscIdDesc(vehicleId).stream()
                .map(documentMapper::toResponse)
                .toList();
    }

    @Override
    @Transactional
    public VehicleDocumentResponse uploadDocument(
            Long vehicleId,
            DocumentType documentType,
            String documentNumber,
            String title,
            LocalDate issueDate,
            LocalDate expiryDate,
            String notes,
            MultipartFile file) {
        Vehicle vehicle = vehicleRepository.findById(vehicleId)
                .orElseThrow(() -> new ResourceNotFoundException("Vehicle", "id", vehicleId));

        if (issueDate != null && expiryDate != null && expiryDate.isBefore(issueDate)) {
            throw new IllegalArgumentException("Expiry date cannot be earlier than issue date");
        }

        String storedFileName = fileStorageService.storeFile(file);
        String originalFileName = StringUtils.cleanPath(
                file.getOriginalFilename() != null ? file.getOriginalFilename() : "document"
        );

        VehicleDocument document = VehicleDocument.builder()
                .vehicle(vehicle)
                .documentType(documentType)
                .documentNumber(trimToNull(documentNumber))
                .title(trimToNull(title))
                .issueDate(issueDate)
                .expiryDate(expiryDate)
                .fileName(originalFileName)
                .storedFileName(storedFileName)
                .contentType(file.getContentType() != null ? file.getContentType() : "application/octet-stream")
                .fileSize(file.getSize())
                .notes(trimToNull(notes))
                .build();

        VehicleDocument saved = documentRepository.save(document);
        log.info("Uploaded document {} for vehicle {}", saved.getId(), vehicleId);
        return documentMapper.toResponse(saved);
    }

    @Override
    public DocumentDownload getDocumentForDownload(Long documentId) {
        VehicleDocument document = documentRepository.findById(documentId)
                .orElseThrow(() -> new ResourceNotFoundException("Document", "id", documentId));
        Resource resource = fileStorageService.loadFileAsResource(document.getStoredFileName());
        String contentType = StringUtils.hasText(document.getContentType())
                ? document.getContentType()
                : "application/octet-stream";
        return new DocumentDownload(resource, document.getFileName(), contentType);
    }

    @Override
    @Transactional
    public void deleteDocument(Long documentId) {
        VehicleDocument document = documentRepository.findById(documentId)
                .orElseThrow(() -> new ResourceNotFoundException("Document", "id", documentId));
        fileStorageService.deleteFile(document.getStoredFileName());
        documentRepository.delete(document);
        log.info("Deleted document {}", documentId);
    }

    private String trimToNull(String value) {
        if (value == null) {
            return null;
        }
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
