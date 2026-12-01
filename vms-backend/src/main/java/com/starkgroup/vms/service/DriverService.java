package com.starkgroup.vms.service;

import com.starkgroup.vms.dto.request.DriverRequest;
import com.starkgroup.vms.dto.response.DriverResponse;
import com.starkgroup.vms.dto.response.PageResponse;
import com.starkgroup.vms.enums.DriverStatus;

import java.util.List;

public interface DriverService {

    PageResponse<DriverResponse> getDrivers(
            String query,
            DriverStatus status,
            int page,
            int size,
            String sortBy,
            String sortDir);

    List<DriverResponse> getAllDrivers();

    DriverResponse getDriverById(Long id);

    DriverResponse createDriver(DriverRequest request);

    DriverResponse updateDriver(Long id, DriverRequest request);

    void deleteDriver(Long id);
}
