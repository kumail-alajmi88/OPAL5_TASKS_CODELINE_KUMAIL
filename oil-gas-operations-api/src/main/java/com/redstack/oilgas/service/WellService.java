package com.redstack.oilgas.service;

import com.redstack.oilgas.dto.AssignRigRequest;
import com.redstack.oilgas.dto.DtoMapper;
import com.redstack.oilgas.dto.WellDTO;
import com.redstack.oilgas.entity.OilField;
import com.redstack.oilgas.entity.Rig;
import com.redstack.oilgas.entity.Well;
import com.redstack.oilgas.exception.BusinessRuleException;
import com.redstack.oilgas.exception.ResourceNotFoundException;
import com.redstack.oilgas.repository.WellRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class WellService {

    private final WellRepository wellRepository;
    private final OilFieldService oilFieldService;
    private final RigService rigService;

    public WellDTO create(WellDTO dto) {
        OilField field = oilFieldService.findActiveEntity(dto.getOilFieldId());
        Rig rig = dto.getRigId() != null ? rigService.findActiveEntity(dto.getRigId()) : null;
        if (rig != null && wellRepository.existsByRigIdAndIsActiveTrueAndIdNot(rig.getId(), -1L)) {
            throw new BusinessRuleException("Rig " + rig.getId() + " is already assigned to another active well");
        }
        Well well = new Well();
        well.setWellCode(dto.getWellCode());
        well.setDepth(dto.getDepth());
        well.setType(dto.getType());
        well.setStatus(dto.getStatus());
        well.setOilField(field);
        well.setRig(rig);
        return convertToDTO(wellRepository.save(well));
    }

    public List<WellDTO> getAll() {
        return convertToDTO(wellRepository.findByIsActiveTrue());
    }

    public WellDTO getById(Long id) {
        return convertToDTO(findActiveEntity(id));
    }

    public WellDTO update(Long id, WellDTO dto) {
        Well well = findActiveEntity(id);
        OilField field = oilFieldService.findActiveEntity(dto.getOilFieldId());
        Rig rig = dto.getRigId() != null ? rigService.findActiveEntity(dto.getRigId()) : null;
        if (rig != null && wellRepository.existsByRigIdAndIsActiveTrueAndIdNot(rig.getId(), id)) {
            throw new BusinessRuleException("Rig " + rig.getId() + " is already assigned to another active well");
        }
        well.setWellCode(dto.getWellCode());
        well.setDepth(dto.getDepth());
        well.setType(dto.getType());
        well.setStatus(dto.getStatus());
        well.setOilField(field);
        well.setRig(rig);
        return convertToDTO(wellRepository.save(well));
    }

    @Transactional
    public void softDelete(Long id) {
        Well well = findActiveEntity(id);
        well.setIsActive(false);
        wellRepository.save(well);
    }

    @Transactional
    public WellDTO assignRig(AssignRigRequest request) {
        Well well = findActiveEntity(request.getWellId());
        Rig rig = rigService.findActiveEntity(request.getRigId());
        if (wellRepository.existsByRigIdAndIsActiveTrueAndIdNot(rig.getId(), well.getId())) {
            throw new BusinessRuleException("Rig " + rig.getId() + " is already assigned to another active well");
        }
        well.setRig(rig);
        return convertToDTO(wellRepository.save(well));
    }

    public List<WellDTO> getProducingWells() {
        return convertToDTO(wellRepository.findActiveByStatus("producing"));
    }

    public Well findActiveEntity(Long id) {
        if (id == null) {
            throw new ResourceNotFoundException("Well id must not be null");
        }
        return wellRepository.findByIdAndIsActiveTrue(id)
                .orElseThrow(() -> new ResourceNotFoundException("Well not found with id: " + id));
    }

    public WellDTO convertToDTO(Well entity) {
        return DtoMapper.convertToDTO(entity);
    }

    public List<WellDTO> convertToDTO(List<Well> entities) {
        return DtoMapper.convertToWellDTOs(entities);
    }
}
