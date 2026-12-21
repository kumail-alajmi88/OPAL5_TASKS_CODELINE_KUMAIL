package com.redstack.oilgas.repository;

import com.redstack.oilgas.entity.Well;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface WellRepository extends JpaRepository<Well, Long> {
    List<Well> findByIsActiveTrue();
    Optional<Well> findByIdAndIsActiveTrue(Long id);
    long countByOilFieldIdAndIsActiveTrue(Long oilFieldId);
    boolean existsByRigIdAndIsActiveTrueAndIdNot(Long rigId, Long wellId);

    @Query("SELECT w FROM Well w WHERE w.isActive = true AND LOWER(w.status) = LOWER(:status)")
    List<Well> findActiveByStatus(@Param("status") String status);
}
