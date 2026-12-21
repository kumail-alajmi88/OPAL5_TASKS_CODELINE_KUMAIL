package com.redstack.oilgas.repository;

import com.redstack.oilgas.entity.Contractor;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface ContractorRepository extends JpaRepository<Contractor, Long> {
    List<Contractor> findByIsActiveTrue();
    Optional<Contractor> findByIdAndIsActiveTrue(Long id);
}
