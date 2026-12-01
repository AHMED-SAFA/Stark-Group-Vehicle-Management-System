package com.starkgroup.vms.repository;

import com.starkgroup.vms.entity.Driver;
import com.starkgroup.vms.entity.Vehicle;
import com.starkgroup.vms.enums.VehicleStatus;
import com.starkgroup.vms.enums.VehicleType;
import jakarta.persistence.criteria.Join;
import jakarta.persistence.criteria.JoinType;
import jakarta.persistence.criteria.Predicate;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.List;

public final class VehicleSpecification {

    private VehicleSpecification() {
    }

    public static Specification<Vehicle> filterBy(
            String query,
            VehicleStatus status,
            VehicleType type,
            Long driverId) {
        return (root, criteriaQuery, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (StringUtils.hasText(query)) {
                String pattern = "%" + query.trim().toLowerCase() + "%";
                Join<Vehicle, Driver> driverJoin = root.join("driver", JoinType.LEFT);
                Predicate searchPredicate = cb.or(
                        cb.like(cb.lower(root.get("vehicleNumber")), pattern),
                        cb.like(cb.lower(root.get("brand")), pattern),
                        cb.like(cb.lower(root.get("model")), pattern),
                        cb.like(cb.lower(root.get("ownerName")), pattern),
                        cb.like(cb.lower(root.get("color")), pattern),
                        cb.like(cb.lower(cb.coalesce(driverJoin.get("fullName"), "")), pattern)
                );
                predicates.add(searchPredicate);
            }

            if (status != null) {
                predicates.add(cb.equal(root.get("status"), status));
            }

            if (type != null) {
                predicates.add(cb.equal(root.get("type"), type));
            }

            if (driverId != null) {
                predicates.add(cb.equal(root.get("driver").get("id"), driverId));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }
}
