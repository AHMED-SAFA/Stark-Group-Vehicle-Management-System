package com.starkgroup.vms.repository;

import com.starkgroup.vms.entity.Vehicle;
import com.starkgroup.vms.enums.VehicleStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface VehicleRepository extends JpaRepository<Vehicle, Long>, JpaSpecificationExecutor<Vehicle> {

    boolean existsByVehicleNumberIgnoreCase(String vehicleNumber);

    boolean existsByVehicleNumberIgnoreCaseAndIdNot(String vehicleNumber, Long id);

    Optional<Vehicle> findByVehicleNumberIgnoreCase(String vehicleNumber);

    List<Vehicle> findAllByOrderByIdDesc();

    long countByStatus(VehicleStatus status);

    long countByDriverId(Long driverId);

    long countByDriverIsNotNull();

    @Modifying
    @Query("UPDATE Vehicle v SET v.driver = null WHERE v.driver.id = :driverId")
    void clearDriverByDriverId(@Param("driverId") Long driverId);

    @Query("SELECT v FROM Vehicle v LEFT JOIN v.driver d WHERE " +
            "LOWER(v.vehicleNumber) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
            "LOWER(v.brand) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
            "LOWER(v.model) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
            "LOWER(v.ownerName) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
            "LOWER(v.color) LIKE LOWER(CONCAT('%', :query, '%')) OR " +
            "LOWER(COALESCE(d.fullName, '')) LIKE LOWER(CONCAT('%', :query, '%')) " +
            "ORDER BY v.id DESC")
    List<Vehicle> searchVehicles(@Param("query") String query);
}
