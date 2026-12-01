package com.starkgroup.vms.repository;

import com.starkgroup.vms.entity.VehicleDocument;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public interface VehicleDocumentRepository extends JpaRepository<VehicleDocument, Long> {

    List<VehicleDocument> findByVehicleIdOrderByExpiryDateAscIdDesc(Long vehicleId);

    void deleteByVehicleId(Long vehicleId);

    long countByVehicleIdAndExpiryDateBefore(Long vehicleId, LocalDate date);

    long countByVehicleIdAndExpiryDateBetween(Long vehicleId, LocalDate start, LocalDate end);

    long countByExpiryDateBefore(LocalDate date);

    long countByExpiryDateBetween(LocalDate start, LocalDate end);

    long countByExpiryDateAfter(LocalDate date);

    @Query("SELECT d FROM VehicleDocument d JOIN FETCH d.vehicle " +
            "WHERE d.expiryDate IS NOT NULL AND d.expiryDate <= :threshold " +
            "ORDER BY d.expiryDate ASC, d.id DESC")
    List<VehicleDocument> findAlertDocuments(@Param("threshold") LocalDate threshold);
}
