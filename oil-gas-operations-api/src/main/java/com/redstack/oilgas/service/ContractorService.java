package com.redstack.oilgas.service;

import com.redstack.oilgas.dto.ContractorDTO;
import com.redstack.oilgas.dto.DtoMapper;
import com.redstack.oilgas.entity.Contractor;
import com.redstack.oilgas.exception.ResourceNotFoundException;
import com.redstack.oilgas.repository.ContractorRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class ContractorService {

    private final ContractorRepository contractorRepository;

    public ContractorDTO create(ContractorDTO dto) {
        Contractor contractor = new Contractor();
        contractor.setName(dto.getName());
        contractor.setEmail(dto.getEmail());
        contractor.setPhoneNumber(dto.getPhoneNumber());
        contractor.setCountry(dto.getCountry());
        return convertToDTO(contractorRepository.save(contractor));
    }

    public List<ContractorDTO> getAll() {
        return convertToDTO(contractorRepository.findByIsActiveTrue());
    }

    public ContractorDTO getById(Long id) {
        return convertToDTO(findActiveEntity(id));
    }

    public ContractorDTO update(Long id, ContractorDTO dto) {
        Contractor contractor = findActiveEntity(id);
        contractor.setName(dto.getName());
        contractor.setEmail(dto.getEmail());
        contractor.setPhoneNumber(dto.getPhoneNumber());
        contractor.setCountry(dto.getCountry());
        return convertToDTO(contractorRepository.save(contractor));
    }

    @Transactional
    public void softDelete(Long id) {
        Contractor contractor = findActiveEntity(id);
        contractor.setIsActive(false);
        contractorRepository.save(contractor);
    }

    public Contractor findActiveEntity(Long id) {
        if (id == null) {
            throw new ResourceNotFoundException("Contractor id must not be null");
        }
        return contractorRepository.findByIdAndIsActiveTrue(id)
                .orElseThrow(() -> new ResourceNotFoundException("Contractor not found with id: " + id));
    }

    public ContractorDTO convertToDTO(Contractor entity) {
        return DtoMapper.convertToDTO(entity);
    }

    public List<ContractorDTO> convertToDTO(List<Contractor> entities) {
        return DtoMapper.convertToContractorDTOs(entities);
    }
}
