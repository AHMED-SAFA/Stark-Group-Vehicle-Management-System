package com.starkgroup.vms.repository;

import com.starkgroup.vms.entity.MaintenanceRecord;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

@Repository
public interface MaintenanceRecordRepository extends JpaRepository<MaintenanceRecord, Long> {

    List<MaintenanceRecord> findByVehicleIdOrderByMaintenanceDateDescIdDesc(Long vehicleId);

    long countByVehicleId(Long vehicleId);

    void deleteByVehicleId(Long vehicleId);

    @Query("SELECT COALESCE(SUM(m.cost), 0) FROM MaintenanceRecord m")
    BigDecimal sumTotalCost();

    @Query("SELECT COALESCE(SUM(m.cost), 0) FROM MaintenanceRecord m " +
            "WHERE m.maintenanceDate >= :startDate AND m.maintenanceDate <= :endDate")
    BigDecimal sumCostBetween(@Param("startDate") LocalDate startDate, @Param("endDate") LocalDate endDate);

    @Query("SELECT m FROM MaintenanceRecord m JOIN FETCH m.vehicle " +
            "ORDER BY m.maintenanceDate DESC, m.id DESC")
    List<MaintenanceRecord> findAllWithVehicleOrderByDateDesc();
}
