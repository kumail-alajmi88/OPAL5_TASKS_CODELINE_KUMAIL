package com.redstack.oilgas.service;

import com.redstack.oilgas.dto.CustomerDTO;
import com.redstack.oilgas.dto.DtoMapper;
import com.redstack.oilgas.entity.Customer;
import com.redstack.oilgas.exception.ResourceNotFoundException;
import com.redstack.oilgas.repository.CustomerRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class CustomerService {

    private final CustomerRepository customerRepository;

    public CustomerDTO create(CustomerDTO dto) {
        Customer customer = new Customer();
        customer.setName(dto.getName());
        customer.setEmail(dto.getEmail());
        customer.setPhoneNumber(dto.getPhoneNumber());
        customer.setCountry(dto.getCountry());
        return convertToDTO(customerRepository.save(customer));
    }

    public List<CustomerDTO> getAll() {
        return convertToDTO(customerRepository.findByIsActiveTrue());
    }

    public CustomerDTO getById(Long id) {
        return convertToDTO(findActiveEntity(id));
    }

    public CustomerDTO update(Long id, CustomerDTO dto) {
        Customer customer = findActiveEntity(id);
        customer.setName(dto.getName());
        customer.setEmail(dto.getEmail());
        customer.setPhoneNumber(dto.getPhoneNumber());
        customer.setCountry(dto.getCountry());
        return convertToDTO(customerRepository.save(customer));
    }

    @Transactional
    public void softDelete(Long id) {
        Customer customer = findActiveEntity(id);
        customer.setIsActive(false);
        customerRepository.save(customer);
    }

    public Customer findActiveEntity(Long id) {
        if (id == null) {
            throw new ResourceNotFoundException("Customer id must not be null");
        }
        return customerRepository.findByIdAndIsActiveTrue(id)
                .orElseThrow(() -> new ResourceNotFoundException("Customer not found with id: " + id));
    }

    public CustomerDTO convertToDTO(Customer entity) {
        return DtoMapper.convertToDTO(entity);
    }

    public List<CustomerDTO> convertToDTO(List<Customer> entities) {
        return DtoMapper.convertToCustomerDTOs(entities);
    }
}
