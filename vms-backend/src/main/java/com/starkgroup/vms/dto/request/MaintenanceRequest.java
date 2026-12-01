package com.starkgroup.vms.dto.request;

import com.starkgroup.vms.enums.MaintenanceType;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class MaintenanceRequest {

    @NotNull(message = "Maintenance date is required")
    private LocalDate maintenanceDate;

    @NotNull(message = "Maintenance type is required")
    private MaintenanceType maintenanceType;

    @NotNull(message = "Cost is required")
    @DecimalMin(value = "0.0", inclusive = true, message = "Cost must be 0 or greater")
    private BigDecimal cost;

    @NotBlank(message = "Workshop/vendor is required")
    @Size(max = 150, message = "Workshop/vendor must not exceed 150 characters")
    private String workshopVendor;

    @Min(value = 0, message = "Odometer reading must be 0 or greater")
    private Integer odometerReading;

    @Size(max = 1000, message = "Notes must not exceed 1000 characters")
    private String notes;
}
