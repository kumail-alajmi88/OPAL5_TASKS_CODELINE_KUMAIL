package com.redstack.oilgas.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class TransferToTankRequest {

    @NotNull(message = "tankId is required")
    private Long tankId;

    @NotNull(message = "volume is required")
    @Positive(message = "Transfer volume must be positive")
    private Double volume;
}
