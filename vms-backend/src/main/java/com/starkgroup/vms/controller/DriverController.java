package com.starkgroup.vms.controller;

import com.starkgroup.vms.dto.request.DriverRequest;
import com.starkgroup.vms.dto.response.ApiResponse;
import com.starkgroup.vms.dto.response.DriverResponse;
import com.starkgroup.vms.dto.response.PageResponse;
import com.starkgroup.vms.enums.DriverStatus;
import com.starkgroup.vms.service.DriverService;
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
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@Slf4j
@RestController
@RequestMapping("/api/drivers")
@RequiredArgsConstructor
public class DriverController {

    private final DriverService driverService;

    @GetMapping
    public ResponseEntity<ApiResponse<PageResponse<DriverResponse>>> getDrivers(
            @RequestParam(required = false) String query,
            @RequestParam(required = false) DriverStatus status,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size,
            @RequestParam(defaultValue = "id") String sortBy,
            @RequestParam(defaultValue = "desc") String sortDir) {
        log.info("REST request to fetch drivers page={}, size={}, status={}", page, size, status);
        PageResponse<DriverResponse> drivers = driverService.getDrivers(query, status, page, size, sortBy, sortDir);
        return ResponseEntity.ok(ApiResponse.success("Drivers retrieved successfully", drivers));
    }

    @GetMapping("/all")
    public ResponseEntity<ApiResponse<List<DriverResponse>>> getAllDrivers() {
        log.info("REST request to fetch all drivers");
        return ResponseEntity.ok(ApiResponse.success("Drivers retrieved successfully", driverService.getAllDrivers()));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<DriverResponse>> getDriverById(@PathVariable Long id) {
        return ResponseEntity.ok(ApiResponse.success("Driver retrieved successfully", driverService.getDriverById(id)));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<DriverResponse>> createDriver(@Valid @RequestBody DriverRequest request) {
        DriverResponse created = driverService.createDriver(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Driver created successfully", created));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<DriverResponse>> updateDriver(
            @PathVariable Long id,
            @Valid @RequestBody DriverRequest request) {
        DriverResponse updated = driverService.updateDriver(id, request);
        return ResponseEntity.ok(ApiResponse.success("Driver updated successfully", updated));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteDriver(@PathVariable Long id) {
        driverService.deleteDriver(id);
        return ResponseEntity.noContent().build();
    }
}
