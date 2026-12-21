package com.redstack.oilgas.service;

import com.redstack.oilgas.dto.DtoMapper;
import com.redstack.oilgas.dto.StorageTankDTO;
import com.redstack.oilgas.dto.TransferToTankRequest;
import com.redstack.oilgas.entity.OilField;
import com.redstack.oilgas.entity.StorageTank;
import com.redstack.oilgas.exception.BusinessRuleException;
import com.redstack.oilgas.exception.ResourceNotFoundException;
import com.redstack.oilgas.repository.StorageTankRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class StorageTankService {

    private final StorageTankRepository storageTankRepository;
    private final OilFieldService oilFieldService;

    public StorageTankDTO create(StorageTankDTO dto) {
        OilField field = oilFieldService.findActiveEntity(dto.getOilFieldId());
        if (dto.getCurrentLevel() > dto.getCapacity()) {
            throw new BusinessRuleException("currentLevel cannot exceed tank capacity");
        }
        StorageTank tank = new StorageTank();
        tank.setTankCode(dto.getTankCode());
        tank.setCapacity(dto.getCapacity());
        tank.setCurrentLevel(dto.getCurrentLevel());
        tank.setProduct(dto.getProduct());
        tank.setOilField(field);
        return convertToDTO(storageTankRepository.save(tank));
    }

    public List<StorageTankDTO> getAll() {
        return convertToDTO(storageTankRepository.findByIsActiveTrue());
    }

    public StorageTankDTO getById(Long id) {
        return convertToDTO(findActiveEntity(id));
    }

    public StorageTankDTO update(Long id, StorageTankDTO dto) {
        StorageTank tank = findActiveEntity(id);
        OilField field = oilFieldService.findActiveEntity(dto.getOilFieldId());
        if (dto.getCurrentLevel() > dto.getCapacity()) {
            throw new BusinessRuleException("currentLevel cannot exceed tank capacity");
        }
        tank.setTankCode(dto.getTankCode());
        tank.setCapacity(dto.getCapacity());
        tank.setCurrentLevel(dto.getCurrentLevel());
        tank.setProduct(dto.getProduct());
        tank.setOilField(field);
        return convertToDTO(storageTankRepository.save(tank));
    }

    @Transactional
    public void softDelete(Long id) {
        StorageTank tank = findActiveEntity(id);
        tank.setIsActive(false);
        storageTankRepository.save(tank);
    }

    @Transactional
    public StorageTankDTO transferToTank(TransferToTankRequest request) {
        StorageTank tank = findActiveEntity(request.getTankId());
        double newLevel = tank.getCurrentLevel() + request.getVolume();
        if (newLevel > tank.getCapacity()) {
            throw new BusinessRuleException("Transfer exceeds tank capacity (" + newLevel + " > " + tank.getCapacity() + ")");
        }
        tank.setCurrentLevel(newLevel);
        return convertToDTO(storageTankRepository.save(tank));
    }

    public List<StorageTankDTO> getTanksAbove90Percent() {
        return convertToDTO(storageTankRepository.findTanksAboveFillRatio(0.90));
    }

    public StorageTank saveEntity(StorageTank tank) {
        return storageTankRepository.save(tank);
    }

    public StorageTank findActiveEntity(Long id) {
        if (id == null) {
            throw new ResourceNotFoundException("StorageTank id must not be null");
        }
        return storageTankRepository.findByIdAndIsActiveTrue(id)
                .orElseThrow(() -> new ResourceNotFoundException("StorageTank not found with id: " + id));
    }

    public StorageTankDTO convertToDTO(StorageTank entity) {
        return DtoMapper.convertToDTO(entity);
    }

    public List<StorageTankDTO> convertToDTO(List<StorageTank> entities) {
        return DtoMapper.convertToStorageTankDTOs(entities);
    }
}
