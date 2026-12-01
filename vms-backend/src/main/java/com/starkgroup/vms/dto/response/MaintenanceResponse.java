package com.starkgroup.vms.dto.response;

import com.starkgroup.vms.enums.MaintenanceType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class MaintenanceResponse {

    private Long id;
    private Long vehicleId;
    private String vehicleNumber;
    private LocalDate maintenanceDate;
    private MaintenanceType maintenanceType;
    private BigDecimal cost;
    private String workshopVendor;
    private Integer odometerReading;
    private String notes;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
