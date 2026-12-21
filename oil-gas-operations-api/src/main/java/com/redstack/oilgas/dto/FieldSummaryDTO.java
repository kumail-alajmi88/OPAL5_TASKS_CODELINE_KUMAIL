package com.redstack.oilgas.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FieldSummaryDTO {

    private Long oilFieldId;
    private String fieldName;
    private long activeWells;
    private long activeTanks;
    private double totalTankCapacity;
    private double totalTankCurrentLevel;
    private long totalShipments;
    private double totalOilVolume;
    private String highestProducingWellCode;
    private Double highestProducingWellOilVolume;
}
