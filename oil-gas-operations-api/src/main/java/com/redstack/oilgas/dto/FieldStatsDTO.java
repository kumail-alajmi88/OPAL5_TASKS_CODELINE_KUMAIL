package com.redstack.oilgas.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class FieldStatsDTO {

    private Long oilFieldId;
    private String fieldName;
    private long activeWellCount;
    private double totalOilVolume;
    private double totalGasVolume;
    private double totalWaterVolume;
}
