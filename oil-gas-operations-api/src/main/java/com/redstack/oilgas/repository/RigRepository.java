package com.redstack.oilgas.repository;

import com.redstack.oilgas.entity.Rig;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface RigRepository extends JpaRepository<Rig, Long> {
    List<Rig> findByIsActiveTrue();
    Optional<Rig> findByIdAndIsActiveTrue(Long id);
}
