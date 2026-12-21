package com.redstack.oilgas.dto;

import com.redstack.oilgas.entity.Contractor;
import com.redstack.oilgas.entity.Customer;
import com.redstack.oilgas.entity.OilField;
import com.redstack.oilgas.entity.ProductionReading;
import com.redstack.oilgas.entity.Rig;
import com.redstack.oilgas.entity.Shipment;
import com.redstack.oilgas.entity.StorageTank;
import com.redstack.oilgas.entity.Well;

import java.util.List;

/**
 * Converts domain entities to response DTOs using the Builder pattern,
 * hiding sensitive contact details, internal flags, and raw audit timestamps.
 */
public final class DtoMapper {

    private DtoMapper() {
    }

    public static OilFieldDTO convertToDTO(OilField entity) {
        return OilFieldDTO.builder()
                .id(entity.getId())
                .name(entity.getName())
                .location(entity.getLocation())
                .region(entity.getRegion())
                .build();
    }

    public static List<OilFieldDTO> convertToDTO(List<OilField> entities) {
        return entities.stream().map(DtoMapper::convertToDTO).toList();
    }

    public static ContractorDTO convertToDTO(Contractor entity) {
        return ContractorDTO.builder()
                .id(entity.getId())
                .name(entity.getName())
                .country(entity.getCountry())
                .build();
    }

    public static List<ContractorDTO> convertToContractorDTOs(List<Contractor> entities) {
        return entities.stream().map(DtoMapper::convertToDTO).toList();
    }

    public static RigDTO convertToDTO(Rig entity) {
        return RigDTO.builder()
                .id(entity.getId())
                .name(entity.getName())
                .model(entity.getModel())
                .capacity(entity.getCapacity())
                .contractorId(entity.getContractor().getId())
                .contractorName(entity.getContractor().getName())
                .build();
    }

    public static List<RigDTO> convertToRigDTOs(List<Rig> entities) {
        return entities.stream().map(DtoMapper::convertToDTO).toList();
    }

    public static WellDTO convertToDTO(Well entity) {
        return WellDTO.builder()
                .id(entity.getId())
                .wellCode(entity.getWellCode())
                .depth(entity.getDepth())
                .type(entity.getType())
                .status(entity.getStatus())
                .oilFieldId(entity.getOilField().getId())
                .oilFieldName(entity.getOilField().getName())
                .rigId(entity.getRig() != null ? entity.getRig().getId() : null)
                .rigName(entity.getRig() != null ? entity.getRig().getName() : null)
                .build();
    }

    public static List<WellDTO> convertToWellDTOs(List<Well> entities) {
        return entities.stream().map(DtoMapper::convertToDTO).toList();
    }

    public static ProductionReadingDTO convertToDTO(ProductionReading entity) {
        return ProductionReadingDTO.builder()
                .id(entity.getId())
                .readingDate(entity.getReadingDate())
                .oilVolume(entity.getOilVolume())
                .gasVolume(entity.getGasVolume())
                .waterVolume(entity.getWaterVolume())
                .wellId(entity.getWell().getId())
                .wellCode(entity.getWell().getWellCode())
                .build();
    }

    public static List<ProductionReadingDTO> convertToProductionReadingDTOs(List<ProductionReading> entities) {
        return entities.stream().map(DtoMapper::convertToDTO).toList();
    }

    public static StorageTankDTO convertToDTO(StorageTank entity) {
        return StorageTankDTO.builder()
                .id(entity.getId())
                .tankCode(entity.getTankCode())
                .capacity(entity.getCapacity())
                .currentLevel(entity.getCurrentLevel())
                .product(entity.getProduct())
                .oilFieldId(entity.getOilField().getId())
                .oilFieldName(entity.getOilField().getName())
                .build();
    }

    public static List<StorageTankDTO> convertToStorageTankDTOs(List<StorageTank> entities) {
        return entities.stream().map(DtoMapper::convertToDTO).toList();
    }

    public static CustomerDTO convertToDTO(Customer entity) {
        return CustomerDTO.builder()
                .id(entity.getId())
                .name(entity.getName())
                .country(entity.getCountry())
                .build();
    }

    public static List<CustomerDTO> convertToCustomerDTOs(List<Customer> entities) {
        return entities.stream().map(DtoMapper::convertToDTO).toList();
    }

    public static ShipmentDTO convertToDTO(Shipment entity) {
        return ShipmentDTO.builder()
                .id(entity.getId())
                .shipmentDate(entity.getShipmentDate())
                .volume(entity.getVolume())
                .destination(entity.getDestination())
                .status(entity.getStatus())
                .storageTankId(entity.getStorageTank().getId())
                .tankCode(entity.getStorageTank().getTankCode())
                .customerId(entity.getCustomer().getId())
                .customerName(entity.getCustomer().getName())
                .build();
    }

    public static List<ShipmentDTO> convertToShipmentDTOs(List<Shipment> entities) {
        return entities.stream().map(DtoMapper::convertToDTO).toList();
    }
}
