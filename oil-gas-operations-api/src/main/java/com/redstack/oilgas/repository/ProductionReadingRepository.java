package com.redstack.oilgas.repository;

import com.redstack.oilgas.entity.ProductionReading;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface ProductionReadingRepository extends JpaRepository<ProductionReading, Long> {
    List<ProductionReading> findByIsActiveTrue();
    Optional<ProductionReading> findByIdAndIsActiveTrue(Long id);

    @Query("""
            SELECT COALESCE(SUM(p.oilVolume), 0)
            FROM ProductionReading p
            WHERE p.isActive = true
              AND p.well.isActive = true
              AND p.well.oilField.id = :fieldId
              AND p.readingDate BETWEEN :startDate AND :endDate
            """)
    Double findTotalOilVolumeByFieldAndDateRange(
            @Param("fieldId") Long fieldId,
            @Param("startDate") LocalDate startDate,
            @Param("endDate") LocalDate endDate
    );

    @Query("""
            SELECT COALESCE(SUM(p.oilVolume), 0), COALESCE(SUM(p.gasVolume), 0), COALESCE(SUM(p.waterVolume), 0)
            FROM ProductionReading p
            WHERE p.isActive = true
              AND p.well.isActive = true
              AND p.well.oilField.id = :fieldId
            """)
    List<Object[]> findTotalVolumesByField(@Param("fieldId") Long fieldId);

    @Query("""
            SELECT p.well.wellCode, COALESCE(SUM(p.oilVolume), 0)
            FROM ProductionReading p
            WHERE p.isActive = true
              AND p.well.isActive = true
              AND p.well.oilField.id = :fieldId
            GROUP BY p.well.id, p.well.wellCode
            ORDER BY SUM(p.oilVolume) DESC
            """)
    List<Object[]> findWellOilTotalsByFieldDesc(@Param("fieldId") Long fieldId);
}
