package com.starkgroup.vms.controller;

import com.starkgroup.vms.dto.request.MaintenanceRequest;
import com.starkgroup.vms.dto.response.ApiResponse;
import com.starkgroup.vms.dto.response.MaintenanceResponse;
import com.starkgroup.vms.service.MaintenanceService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Slf4j
@RestController
@RequestMapping("/api")
@RequiredArgsConstructor
public class MaintenanceController {

    private final MaintenanceService maintenanceService;

    @GetMapping("/vehicles/{vehicleId}/maintenance")
    public ResponseEntity<ApiResponse<List<MaintenanceResponse>>> getMaintenanceHistory(
            @PathVariable Long vehicleId) {
        List<MaintenanceResponse> records = maintenanceService.getMaintenanceHistory(vehicleId);
        return ResponseEntity.ok(ApiResponse.success("Maintenance history retrieved successfully", records));
    }

    @PostMapping("/vehicles/{vehicleId}/maintenance")
    public ResponseEntity<ApiResponse<MaintenanceResponse>> addMaintenanceRecord(
            @PathVariable Long vehicleId,
            @Valid @RequestBody MaintenanceRequest request) {
        MaintenanceResponse created = maintenanceService.addMaintenanceRecord(vehicleId, request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Maintenance record created successfully", created));
    }

    @PutMapping("/maintenance/{id}")
    public ResponseEntity<ApiResponse<MaintenanceResponse>> updateMaintenanceRecord(
            @PathVariable Long id,
            @Valid @RequestBody MaintenanceRequest request) {
        MaintenanceResponse updated = maintenanceService.updateMaintenanceRecord(id, request);
        return ResponseEntity.ok(ApiResponse.success("Maintenance record updated successfully", updated));
    }

    @DeleteMapping("/maintenance/{id}")
    public ResponseEntity<Void> deleteMaintenanceRecord(@PathVariable Long id) {
        maintenanceService.deleteMaintenanceRecord(id);
        return ResponseEntity.noContent().build();
    }
}
