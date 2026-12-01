package com.starkgroup.vms.service;

import com.starkgroup.vms.dto.request.DriverRequest;
import com.starkgroup.vms.dto.response.DriverResponse;
import com.starkgroup.vms.dto.response.PageResponse;
import com.starkgroup.vms.entity.Driver;
import com.starkgroup.vms.enums.DriverStatus;
import com.starkgroup.vms.exception.DuplicateResourceException;
import com.starkgroup.vms.exception.ResourceNotFoundException;
import com.starkgroup.vms.mapper.DriverMapper;
import com.starkgroup.vms.repository.DriverRepository;
import com.starkgroup.vms.repository.DriverSpecification;
import com.starkgroup.vms.repository.VehicleRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Set;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class DriverServiceImpl implements DriverService {

    private static final Set<String> ALLOWED_SORT_FIELDS = Set.of(
            "id", "fullName", "licenseNumber", "phone", "status", "licenseExpiryDate"
    );

    private final DriverRepository driverRepository;
    private final VehicleRepository vehicleRepository;
    private final DriverMapper driverMapper;

    @Override
    public PageResponse<DriverResponse> getDrivers(
            String query,
            DriverStatus status,
            int page,
            int size,
            String sortBy,
            String sortDir) {
        int safePage = Math.max(page, 0);
        int safeSize = Math.min(Math.max(size, 1), 100);
        String safeSortBy = ALLOWED_SORT_FIELDS.contains(sortBy) ? sortBy : "id";
        Sort.Direction direction = "asc".equalsIgnoreCase(sortDir) ? Sort.Direction.ASC : Sort.Direction.DESC;
        Pageable pageable = PageRequest.of(safePage, safeSize, Sort.by(direction, safeSortBy));

        Page<Driver> driverPage = driverRepository.findAll(
                DriverSpecification.filterBy(query, status),
                pageable
        );

        return PageResponse.from(driverPage.map(this::toResponse));
    }

    @Override
    public List<DriverResponse> getAllDrivers() {
        return driverRepository.findAllByOrderByFullNameAsc().stream()
                .map(this::toResponse)
                .toList();
    }

    @Override
    public DriverResponse getDriverById(Long id) {
        Driver driver = findDriverOrThrow(id);
        return toResponse(driver);
    }

    @Override
    @Transactional
    public DriverResponse createDriver(DriverRequest request) {
        String normalizedLicense = request.getLicenseNumber().trim().toUpperCase();
        log.info("Creating driver with license number: {}", normalizedLicense);

        if (driverRepository.existsByLicenseNumberIgnoreCase(normalizedLicense)) {
            throw new DuplicateResourceException(
                    String.format("Driver with license number '%s' already exists", normalizedLicense)
            );
        }

        Driver driver = driverMapper.toEntity(request);
        Driver saved = driverRepository.save(driver);
        return toResponse(saved);
    }

    @Override
    @Transactional
    public DriverResponse updateDriver(Long id, DriverRequest request) {
        String normalizedLicense = request.getLicenseNumber().trim().toUpperCase();
        log.info("Updating driver {} with license number: {}", id, normalizedLicense);

        Driver existing = findDriverOrThrow(id);
        if (driverRepository.existsByLicenseNumberIgnoreCaseAndIdNot(normalizedLicense, id)) {
            throw new DuplicateResourceException(
                    String.format("Driver with license number '%s' already exists for another driver", normalizedLicense)
            );
        }

        driverMapper.updateEntityFromRequest(existing, request);
        Driver saved = driverRepository.save(existing);
        return toResponse(saved);
    }

    @Override
    @Transactional
    public void deleteDriver(Long id) {
        log.info("Deleting driver with id: {}", id);
        if (!driverRepository.existsById(id)) {
            throw new ResourceNotFoundException("Driver", "id", id);
        }
        vehicleRepository.clearDriverByDriverId(id);
        driverRepository.deleteById(id);
    }

    private Driver findDriverOrThrow(Long id) {
        return driverRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Driver", "id", id));
    }

    private DriverResponse toResponse(Driver driver) {
        long assignedCount = driver.getId() != null ? vehicleRepository.countByDriverId(driver.getId()) : 0L;
        return driverMapper.toResponse(driver, assignedCount);
    }
}
