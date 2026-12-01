package com.starkgroup.vms.service;

import com.starkgroup.vms.dto.request.MaintenanceRequest;
import com.starkgroup.vms.dto.response.MaintenanceResponse;
import com.starkgroup.vms.entity.MaintenanceRecord;
import com.starkgroup.vms.entity.Vehicle;
import com.starkgroup.vms.exception.ResourceNotFoundException;
import com.starkgroup.vms.mapper.MaintenanceMapper;
import com.starkgroup.vms.repository.MaintenanceRecordRepository;
import com.starkgroup.vms.repository.VehicleRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class MaintenanceServiceImpl implements MaintenanceService {

    private final VehicleRepository vehicleRepository;
    private final MaintenanceRecordRepository maintenanceRepository;
    private final MaintenanceMapper maintenanceMapper;

    @Override
    public List<MaintenanceResponse> getMaintenanceHistory(Long vehicleId) {
        if (!vehicleRepository.existsById(vehicleId)) {
            throw new ResourceNotFoundException("Vehicle", "id", vehicleId);
        }
        return maintenanceRepository.findByVehicleIdOrderByMaintenanceDateDescIdDesc(vehicleId).stream()
                .map(maintenanceMapper::toResponse)
                .toList();
    }

    @Override
    @Transactional
    public MaintenanceResponse addMaintenanceRecord(Long vehicleId, MaintenanceRequest request) {
        Vehicle vehicle = vehicleRepository.findById(vehicleId)
                .orElseThrow(() -> new ResourceNotFoundException("Vehicle", "id", vehicleId));

        MaintenanceRecord record = maintenanceMapper.toEntity(request, vehicle);
        MaintenanceRecord saved = maintenanceRepository.save(record);
        log.info("Added maintenance record {} for vehicle {}", saved.getId(), vehicleId);
        return maintenanceMapper.toResponse(saved);
    }

    @Override
    @Transactional
    public MaintenanceResponse updateMaintenanceRecord(Long id, MaintenanceRequest request) {
        MaintenanceRecord existing = maintenanceRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Maintenance record", "id", id));

        maintenanceMapper.updateEntityFromRequest(existing, request);
        MaintenanceRecord saved = maintenanceRepository.save(existing);
        log.info("Updated maintenance record {}", id);
        return maintenanceMapper.toResponse(saved);
    }

    @Override
    @Transactional
    public void deleteMaintenanceRecord(Long id) {
        if (!maintenanceRepository.existsById(id)) {
            throw new ResourceNotFoundException("Maintenance record", "id", id);
        }
        maintenanceRepository.deleteById(id);
        log.info("Deleted maintenance record {}", id);
    }
}
