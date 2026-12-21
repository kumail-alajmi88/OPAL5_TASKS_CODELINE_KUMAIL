package com.redstack.oilgas.service;

import com.redstack.oilgas.dto.DtoMapper;
import com.redstack.oilgas.dto.RigDTO;
import com.redstack.oilgas.entity.Contractor;
import com.redstack.oilgas.entity.Rig;
import com.redstack.oilgas.exception.ResourceNotFoundException;
import com.redstack.oilgas.repository.RigRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class RigService {

    private final RigRepository rigRepository;
    private final ContractorService contractorService;

    public RigDTO create(RigDTO dto) {
        Contractor contractor = contractorService.findActiveEntity(dto.getContractorId());
        Rig rig = new Rig();
        rig.setName(dto.getName());
        rig.setModel(dto.getModel());
        rig.setCapacity(dto.getCapacity());
        rig.setContractor(contractor);
        return convertToDTO(rigRepository.save(rig));
    }

    public List<RigDTO> getAll() {
        return convertToDTO(rigRepository.findByIsActiveTrue());
    }

    public RigDTO getById(Long id) {
        return convertToDTO(findActiveEntity(id));
    }

    public RigDTO update(Long id, RigDTO dto) {
        Rig rig = findActiveEntity(id);
        Contractor contractor = contractorService.findActiveEntity(dto.getContractorId());
        rig.setName(dto.getName());
        rig.setModel(dto.getModel());
        rig.setCapacity(dto.getCapacity());
        rig.setContractor(contractor);
        return convertToDTO(rigRepository.save(rig));
    }

    @Transactional
    public void softDelete(Long id) {
        Rig rig = findActiveEntity(id);
        rig.setIsActive(false);
        rigRepository.save(rig);
    }

    public Rig findActiveEntity(Long id) {
        if (id == null) {
            throw new ResourceNotFoundException("Rig id must not be null");
        }
        return rigRepository.findByIdAndIsActiveTrue(id)
                .orElseThrow(() -> new ResourceNotFoundException("Rig not found with id: " + id));
    }

    public RigDTO convertToDTO(Rig entity) {
        return DtoMapper.convertToDTO(entity);
    }

    public List<RigDTO> convertToDTO(List<Rig> entities) {
        return DtoMapper.convertToRigDTOs(entities);
    }
}
