package com.starkgroup.vms.dto.request;

import com.starkgroup.vms.enums.VehicleStatus;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class VehicleStatusUpdateRequest {

    @NotNull(message = "Status is required (ACTIVE, INACTIVE, MAINTENANCE)")
    private VehicleStatus status;
}
