package com.redstack.oilgas.repository;

import com.redstack.oilgas.entity.Shipment;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface ShipmentRepository extends JpaRepository<Shipment, Long> {
    List<Shipment> findByIsActiveTrue();
    Optional<Shipment> findByIdAndIsActiveTrue(Long id);
    long countByStorageTankOilFieldIdAndIsActiveTrue(Long oilFieldId);
}
