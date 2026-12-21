package com.redstack.oilgas.service;

import com.redstack.oilgas.dto.DtoMapper;
import com.redstack.oilgas.dto.FieldStatsDTO;
import com.redstack.oilgas.dto.FieldSummaryDTO;
import com.redstack.oilgas.dto.OilFieldDTO;
import com.redstack.oilgas.entity.OilField;
import com.redstack.oilgas.entity.StorageTank;
import com.redstack.oilgas.exception.ResourceNotFoundException;
import com.redstack.oilgas.repository.OilFieldRepository;
import com.redstack.oilgas.repository.ProductionReadingRepository;
import com.redstack.oilgas.repository.ShipmentRepository;
import com.redstack.oilgas.repository.StorageTankRepository;
import com.redstack.oilgas.repository.WellRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;

@Service
@RequiredArgsConstructor
public class OilFieldService {

    private final OilFieldRepository oilFieldRepository;
    private final WellRepository wellRepository;
    private final ProductionReadingRepository productionReadingRepository;
    private final StorageTankRepository storageTankRepository;
    private final ShipmentRepository shipmentRepository;

    public OilFieldDTO create(OilFieldDTO dto) {
        OilField field = new OilField();
        field.setName(dto.getName());
        field.setLocation(dto.getLocation());
        field.setRegion(dto.getRegion());
        return convertToDTO(oilFieldRepository.save(field));
    }

    public List<OilFieldDTO> getAll() {
        return convertToDTO(oilFieldRepository.findByIsActiveTrue());
    }

    public OilFieldDTO getById(Long id) {
        return convertToDTO(findActiveEntity(id));
    }

    public OilFieldDTO update(Long id, OilFieldDTO dto) {
        OilField field = findActiveEntity(id);
        field.setName(dto.getName());
        field.setLocation(dto.getLocation());
        field.setRegion(dto.getRegion());
        return convertToDTO(oilFieldRepository.save(field));
    }

    @Transactional
    public void softDelete(Long id) {
        OilField field = findActiveEntity(id);
        field.setIsActive(false);
        oilFieldRepository.save(field);
    }

    public Double getTotalOilVolume(Long fieldId, LocalDate startDate, LocalDate endDate) {
        findActiveEntity(fieldId);
        return productionReadingRepository.findTotalOilVolumeByFieldAndDateRange(fieldId, startDate, endDate);
    }

    public FieldStatsDTO getFieldStats(Long fieldId) {
        OilField field = findActiveEntity(fieldId);
        long activeWells = wellRepository.countByOilFieldIdAndIsActiveTrue(fieldId);
        Object[] sums = productionReadingRepository.findTotalVolumesByField(fieldId).get(0);
        return FieldStatsDTO.builder()
                .oilFieldId(field.getId())
                .fieldName(field.getName())
                .activeWellCount(activeWells)
                .totalOilVolume(((Number) sums[0]).doubleValue())
                .totalGasVolume(((Number) sums[1]).doubleValue())
                .totalWaterVolume(((Number) sums[2]).doubleValue())
                .build();
    }

    public FieldSummaryDTO getFieldSummary(Long fieldId) {
        OilField field = findActiveEntity(fieldId);
        long activeWells = wellRepository.countByOilFieldIdAndIsActiveTrue(fieldId);
        List<StorageTank> tanks = storageTankRepository.findByOilFieldIdAndIsActiveTrue(fieldId);
        double totalCapacity = tanks.stream().mapToDouble(StorageTank::getCapacity).sum();
        double totalCurrent = tanks.stream().mapToDouble(StorageTank::getCurrentLevel).sum();
        long totalShipments = shipmentRepository.countByStorageTankOilFieldIdAndIsActiveTrue(fieldId);
        Object[] sums = productionReadingRepository.findTotalVolumesByField(fieldId).get(0);
        List<Object[]> topWells = productionReadingRepository.findWellOilTotalsByFieldDesc(fieldId);
        String topWellCode = topWells.isEmpty() ? null : (String) topWells.get(0)[0];
        Double topWellOil = topWells.isEmpty() ? 0.0 : ((Number) topWells.get(0)[1]).doubleValue();

        return FieldSummaryDTO.builder()
                .oilFieldId(field.getId())
                .fieldName(field.getName())
                .activeWells(activeWells)
                .activeTanks(tanks.size())
                .totalTankCapacity(totalCapacity)
                .totalTankCurrentLevel(totalCurrent)
                .totalShipments(totalShipments)
                .totalOilVolume(((Number) sums[0]).doubleValue())
                .highestProducingWellCode(topWellCode)
                .highestProducingWellOilVolume(topWellOil)
                .build();
    }

    public OilField findActiveEntity(Long id) {
        if (id == null) {
            throw new ResourceNotFoundException("OilField id must not be null");
        }
        return oilFieldRepository.findByIdAndIsActiveTrue(id)
                .orElseThrow(() -> new ResourceNotFoundException("OilField not found with id: " + id));
    }

    public OilFieldDTO convertToDTO(OilField entity) {
        return DtoMapper.convertToDTO(entity);
    }

    public List<OilFieldDTO> convertToDTO(List<OilField> entities) {
        return DtoMapper.convertToDTO(entities);
    }
}
