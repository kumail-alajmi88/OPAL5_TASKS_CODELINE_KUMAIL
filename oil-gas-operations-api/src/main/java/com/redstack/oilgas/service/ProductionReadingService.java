package com.redstack.oilgas.service;

import com.redstack.oilgas.dto.DtoMapper;
import com.redstack.oilgas.dto.ProductionReadingDTO;
import com.redstack.oilgas.entity.ProductionReading;
import com.redstack.oilgas.entity.Well;
import com.redstack.oilgas.exception.BusinessRuleException;
import com.redstack.oilgas.exception.ResourceNotFoundException;
import com.redstack.oilgas.repository.ProductionReadingRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class ProductionReadingService {

    private final ProductionReadingRepository productionReadingRepository;
    private final WellService wellService;

    @Transactional
    public ProductionReadingDTO create(ProductionReadingDTO dto) {
        Well well = wellService.findActiveEntity(dto.getWellId());
        validateProducingAndVolumes(well, dto);
        ProductionReading reading = new ProductionReading();
        reading.setReadingDate(dto.getReadingDate());
        reading.setOilVolume(dto.getOilVolume());
        reading.setGasVolume(dto.getGasVolume());
        reading.setWaterVolume(dto.getWaterVolume());
        reading.setWell(well);
        return convertToDTO(productionReadingRepository.save(reading));
    }

    public List<ProductionReadingDTO> getAll() {
        return convertToDTO(productionReadingRepository.findByIsActiveTrue());
    }

    public ProductionReadingDTO getById(Long id) {
        return convertToDTO(findActiveEntity(id));
    }

    @Transactional
    public ProductionReadingDTO update(Long id, ProductionReadingDTO dto) {
        ProductionReading reading = findActiveEntity(id);
        Well well = wellService.findActiveEntity(dto.getWellId());
        validateProducingAndVolumes(well, dto);
        reading.setReadingDate(dto.getReadingDate());
        reading.setOilVolume(dto.getOilVolume());
        reading.setGasVolume(dto.getGasVolume());
        reading.setWaterVolume(dto.getWaterVolume());
        reading.setWell(well);
        return convertToDTO(productionReadingRepository.save(reading));
    }

    @Transactional
    public void softDelete(Long id) {
        ProductionReading reading = findActiveEntity(id);
        reading.setIsActive(false);
        productionReadingRepository.save(reading);
    }

    private void validateProducingAndVolumes(Well well, ProductionReadingDTO dto) {
        if (!"producing".equalsIgnoreCase(well.getStatus())) {
            throw new BusinessRuleException("Cannot record production: well " + well.getWellCode()
                    + " has status '" + well.getStatus() + "' (must be 'producing')");
        }
        if (dto.getOilVolume() < 0 || dto.getGasVolume() < 0 || dto.getWaterVolume() < 0) {
            throw new BusinessRuleException("Production volumes cannot be negative");
        }
    }

    public ProductionReading findActiveEntity(Long id) {
        if (id == null) {
            throw new ResourceNotFoundException("ProductionReading id must not be null");
        }
        return productionReadingRepository.findByIdAndIsActiveTrue(id)
                .orElseThrow(() -> new ResourceNotFoundException("ProductionReading not found with id: " + id));
    }

    public ProductionReadingDTO convertToDTO(ProductionReading entity) {
        return DtoMapper.convertToDTO(entity);
    }

    public List<ProductionReadingDTO> convertToDTO(List<ProductionReading> entities) {
        return DtoMapper.convertToProductionReadingDTOs(entities);
    }
}
