package com.redstack.oilgas.repository;

import com.redstack.oilgas.entity.Customer;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface CustomerRepository extends JpaRepository<Customer, Long> {
    List<Customer> findByIsActiveTrue();
    Optional<Customer> findByIdAndIsActiveTrue(Long id);
}
