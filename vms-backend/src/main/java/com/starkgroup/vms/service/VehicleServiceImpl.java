package com.starkgroup.vms.service;

import com.starkgroup.vms.dto.request.VehicleRequest;
import com.starkgroup.vms.dto.response.PageResponse;
import com.starkgroup.vms.dto.response.VehicleResponse;
import com.starkgroup.vms.entity.Driver;
import com.starkgroup.vms.entity.Vehicle;
import com.starkgroup.vms.entity.VehicleDocument;
import com.starkgroup.vms.enums.VehicleStatus;
import com.starkgroup.vms.enums.VehicleType;
import com.starkgroup.vms.exception.DuplicateVehicleNumberException;
import com.starkgroup.vms.exception.ResourceNotFoundException;
import com.starkgroup.vms.mapper.VehicleMapper;
import com.starkgroup.vms.repository.DriverRepository;
import com.starkgroup.vms.repository.MaintenanceRecordRepository;
import com.starkgroup.vms.repository.VehicleDocumentRepository;
import com.starkgroup.vms.repository.VehicleRepository;
import com.starkgroup.vms.repository.VehicleSpecification;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.util.List;
import java.util.Set;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class VehicleServiceImpl implements VehicleService {

    private static final Set<String> ALLOWED_SORT_FIELDS = Set.of(
            "id", "vehicleNumber", "brand", "model", "type", "year", "ownerName", "status", "registrationDate"
    );

    private final VehicleRepository vehicleRepository;
    private final DriverRepository driverRepository;
    private final VehicleDocumentRepository documentRepository;
    private final MaintenanceRecordRepository maintenanceRepository;
    private final FileStorageService fileStorageService;
    private final VehicleMapper vehicleMapper;

    @Value("${app.document.expiring-soon-days:30}")
    private int expiringSoonDays = 30;

    @Override
    @Transactional
    public VehicleResponse createVehicle(VehicleRequest request) {
        String normalizedVehicleNumber = request.getVehicleNumber().trim().toUpperCase();
        log.info("Creating vehicle with vehicle number: {}", normalizedVehicleNumber);

        if (vehicleRepository.existsByVehicleNumberIgnoreCase(normalizedVehicleNumber)) {
            log.warn("Vehicle creation failed: Vehicle number '{}' already exists", normalizedVehicleNumber);
            throw new DuplicateVehicleNumberException(
                    String.format("Vehicle with number '%s' already exists", normalizedVehicleNumber)
            );
        }

        Vehicle vehicle = vehicleMapper.toEntity(request);
        vehicle.setDriver(resolveDriver(request.getDriverId()));

        Vehicle savedVehicle = vehicleRepository.save(vehicle);
        log.info("Vehicle created successfully with id: {}", savedVehicle.getId());

        return enrichResponse(savedVehicle);
    }

    @Override
    public List<VehicleResponse> getAllVehicles() {
        log.info("Fetching all vehicles");
        return vehicleRepository.findAllByOrderByIdDesc().stream()
                .map(this::enrichResponse)
                .toList();
    }

    @Override
    public PageResponse<VehicleResponse> getVehicles(
            String query,
            VehicleStatus status,
            VehicleType type,
            Long driverId,
            int page,
            int size,
            String sortBy,
            String sortDir) {
        int safePage = Math.max(page, 0);
        int safeSize = Math.min(Math.max(size, 1), 100);
        String safeSortBy = ALLOWED_SORT_FIELDS.contains(sortBy) ? sortBy : "id";
        Sort.Direction direction = "asc".equalsIgnoreCase(sortDir) ? Sort.Direction.ASC : Sort.Direction.DESC;
        Pageable pageable = PageRequest.of(safePage, safeSize, Sort.by(direction, safeSortBy));

        Page<Vehicle> vehiclePage = vehicleRepository.findAll(
                VehicleSpecification.filterBy(query, status, type, driverId),
                pageable
        );

        return PageResponse.from(vehiclePage.map(this::enrichResponse));
    }

    @Override
    public VehicleResponse getVehicleById(Long id) {
        log.info("Fetching vehicle by id: {}", id);
        Vehicle vehicle = findVehicleOrThrow(id);
        return enrichResponse(vehicle);
    }

    @Override
    @Transactional
    public VehicleResponse updateVehicle(Long id, VehicleRequest request) {
        String normalizedVehicleNumber = request.getVehicleNumber().trim().toUpperCase();
        log.info("Updating vehicle with id: {}, vehicle number: {}", id, normalizedVehicleNumber);

        Vehicle existingVehicle = findVehicleOrThrow(id);

        if (vehicleRepository.existsByVehicleNumberIgnoreCaseAndIdNot(normalizedVehicleNumber, id)) {
            log.warn("Vehicle update failed: Vehicle number '{}' is already in use by another vehicle", normalizedVehicleNumber);
            throw new DuplicateVehicleNumberException(
                    String.format("Vehicle with number '%s' already exists for another vehicle", normalizedVehicleNumber)
            );
        }

        vehicleMapper.updateEntityFromRequest(existingVehicle, request);
        existingVehicle.setDriver(resolveDriver(request.getDriverId()));

        Vehicle updatedVehicle = vehicleRepository.save(existingVehicle);
        log.info("Vehicle updated successfully with id: {}", updatedVehicle.getId());

        return enrichResponse(updatedVehicle);
    }

    @Override
    @Transactional
    public VehicleResponse updateVehicleStatus(Long id, VehicleStatus status) {
        log.info("Updating vehicle {} status to {}", id, status);
        Vehicle vehicle = findVehicleOrThrow(id);
        vehicle.setStatus(status);
        Vehicle saved = vehicleRepository.save(vehicle);
        return enrichResponse(saved);
    }

    @Override
    @Transactional
    public VehicleResponse assignDriver(Long vehicleId, Long driverId) {
        log.info("Assigning driver {} to vehicle {}", driverId, vehicleId);
        Vehicle vehicle = findVehicleOrThrow(vehicleId);
        vehicle.setDriver(resolveDriver(driverId));
        Vehicle saved = vehicleRepository.save(vehicle);
        return enrichResponse(saved);
    }

    @Override
    @Transactional
    public void deleteVehicle(Long id) {
        log.info("Deleting vehicle with id: {}", id);
        if (!vehicleRepository.existsById(id)) {
            log.warn("Vehicle delete failed: Vehicle with id {} not found", id);
            throw new ResourceNotFoundException("Vehicle", "id", id);
        }

        List<VehicleDocument> docs = documentRepository.findByVehicleIdOrderByExpiryDateAscIdDesc(id);
        for (VehicleDocument doc : docs) {
            fileStorageService.deleteFile(doc.getStoredFileName());
        }
        documentRepository.deleteByVehicleId(id);
        maintenanceRepository.deleteByVehicleId(id);
        vehicleRepository.deleteById(id);
        log.info("Vehicle deleted successfully with id: {}", id);
    }

    @Override
    public List<VehicleResponse> searchVehicles(String query) {
        if (!StringUtils.hasText(query)) {
            log.info("Search query is empty, returning all vehicles");
            return getAllVehicles();
        }

        String trimmedQuery = query.trim();
        log.info("Searching vehicles with query: '{}'", trimmedQuery);
        return vehicleRepository.searchVehicles(trimmedQuery).stream()
                .map(this::enrichResponse)
                .toList();
    }

    private Vehicle findVehicleOrThrow(Long id) {
        return vehicleRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Vehicle", "id", id));
    }

    private Driver resolveDriver(Long driverId) {
        if (driverId == null) {
            return null;
        }
        return driverRepository.findById(driverId)
                .orElseThrow(() -> new ResourceNotFoundException("Driver", "id", driverId));
    }

    private VehicleResponse enrichResponse(Vehicle vehicle) {
        if (vehicle.getId() == null) {
            return vehicleMapper.toResponse(vehicle);
        }
        LocalDate today = LocalDate.now();
        LocalDate threshold = today.plusDays(expiringSoonDays);
        long expired = documentRepository.countByVehicleIdAndExpiryDateBefore(vehicle.getId(), today);
        long expiringSoon = documentRepository.countByVehicleIdAndExpiryDateBetween(vehicle.getId(), today, threshold);
        long maintenanceCount = maintenanceRepository.countByVehicleId(vehicle.getId());
        return vehicleMapper.toResponse(vehicle, expired, expiringSoon, maintenanceCount);
    }
}
