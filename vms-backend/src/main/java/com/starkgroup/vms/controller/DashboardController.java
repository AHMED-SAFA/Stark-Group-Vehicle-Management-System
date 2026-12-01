package com.starkgroup.vms.controller;

import com.starkgroup.vms.dto.response.ApiResponse;
import com.starkgroup.vms.dto.response.DashboardSummaryResponse;
import com.starkgroup.vms.service.DashboardService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/dashboard")
@RequiredArgsConstructor
public class DashboardController {

    private final DashboardService dashboardService;

    @GetMapping("/summary")
    public ResponseEntity<ApiResponse<DashboardSummaryResponse>> getDashboardSummary() {
        return ResponseEntity.ok(
                ApiResponse.success("Dashboard summary retrieved successfully", dashboardService.getDashboardSummary())
        );
    }
}
