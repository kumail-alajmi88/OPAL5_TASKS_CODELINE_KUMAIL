package com.redstack.oilgas.repository;

import com.redstack.oilgas.entity.OilField;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface OilFieldRepository extends JpaRepository<OilField, Long> {
    List<OilField> findByIsActiveTrue();
    Optional<OilField> findByIdAndIsActiveTrue(Long id);
}
