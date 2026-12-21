package com.redstack.oilgas.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class StorageTankDTO {

    private Long id;

    @NotBlank(message = "tankCode is required")
    @Size(max = 50, message = "tankCode must be at most 50 characters")
    private String tankCode;

    @NotNull(message = "capacity is required")
    @Positive(message = "capacity must be positive")
    private Double capacity;

    @NotNull(message = "currentLevel is required")
    @PositiveOrZero(message = "currentLevel cannot be negative")
    private Double currentLevel;

    @NotBlank(message = "product is required")
    @Size(max = 60, message = "product must be at most 60 characters")
    private String product;

    @NotNull(message = "oilFieldId is required")
    private Long oilFieldId;

    private String oilFieldName;
}
