package com.starkgroup.vms.controller;

import com.starkgroup.vms.dto.response.ApiResponse;
import com.starkgroup.vms.dto.response.VehicleDocumentResponse;
import com.starkgroup.vms.enums.DocumentType;
import com.starkgroup.vms.service.VehicleDocumentService;
import com.starkgroup.vms.service.VehicleDocumentService.DocumentDownload;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.core.io.Resource;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.time.LocalDate;
import java.util.List;

@Slf4j
@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
public class VehicleDocumentController {

    private final VehicleDocumentService documentService;

    @GetMapping("/vehicles/{vehicleId}/documents")
    public ResponseEntity<ApiResponse<List<VehicleDocumentResponse>>> getVehicleDocuments(
            @PathVariable Long vehicleId) {
        List<VehicleDocumentResponse> docs = documentService.getDocumentsByVehicle(vehicleId);
        return ResponseEntity.ok(ApiResponse.success("Vehicle documents retrieved successfully", docs));
    }

    @PostMapping(value = "/vehicles/{vehicleId}/documents", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<ApiResponse<VehicleDocumentResponse>> uploadVehicleDocument(
            @PathVariable Long vehicleId,
            @RequestParam("documentType") DocumentType documentType,
            @RequestParam(value = "documentNumber", required = false) String documentNumber,
            @RequestParam(value = "title", required = false) String title,
            @RequestParam(value = "issueDate", required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate issueDate,
            @RequestParam(value = "expiryDate", required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate expiryDate,
            @RequestParam(value = "notes", required = false) String notes,
            @RequestParam("file") MultipartFile file) {
        VehicleDocumentResponse uploaded = documentService.uploadDocument(
                vehicleId, documentType, documentNumber, title, issueDate, expiryDate, notes, file);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Document uploaded successfully", uploaded));
    }

    @GetMapping("/documents/{documentId}/download")
    public ResponseEntity<Resource> downloadDocument(@PathVariable Long documentId) {
        DocumentDownload download = documentService.getDocumentForDownload(documentId);
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(download.contentType()))
                .header(HttpHeaders.CONTENT_DISPOSITION,
                        "attachment; filename=\"" + download.fileName().replace("\"", "_") + "\"")
                .body(download.resource());
    }

    @DeleteMapping("/documents/{documentId}")
    public ResponseEntity<Void> deleteDocument(@PathVariable Long documentId) {
        documentService.deleteDocument(documentId);
        return ResponseEntity.noContent().build();
    }
}
