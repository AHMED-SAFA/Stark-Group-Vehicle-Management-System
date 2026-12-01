package com.starkgroup.vms.dto.response;

import com.starkgroup.vms.enums.DriverStatus;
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
public class DriverResponse {

    private Long id;
    private String fullName;
    private String licenseNumber;
    private String phone;
    private String email;
    private LocalDate licenseExpiryDate;
    private String address;
    private DriverStatus status;
    private long assignedVehicleCount;
    private LocalDateTime createdAt;
    private LocalDateTime updatedAt;
}
