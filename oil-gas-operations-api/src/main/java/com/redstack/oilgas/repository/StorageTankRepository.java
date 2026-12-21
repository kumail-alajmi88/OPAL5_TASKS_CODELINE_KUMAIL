package com.redstack.oilgas.repository;

import com.redstack.oilgas.entity.StorageTank;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface StorageTankRepository extends JpaRepository<StorageTank, Long> {
    List<StorageTank> findByIsActiveTrue();
    Optional<StorageTank> findByIdAndIsActiveTrue(Long id);
    List<StorageTank> findByOilFieldIdAndIsActiveTrue(Long oilFieldId);

    @Query("SELECT t FROM StorageTank t WHERE t.isActive = true AND t.capacity > 0 AND (t.currentLevel / t.capacity) > :threshold")
    List<StorageTank> findTanksAboveFillRatio(@Param("threshold") double threshold);
}
