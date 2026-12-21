package com.redstack.oilgas.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PastOrPresent;
import jakarta.validation.constraints.PositiveOrZero;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ProductionReadingDTO {

    private Long id;

    @NotNull(message = "readingDate is required")
    @PastOrPresent(message = "readingDate cannot be in the future")
    private LocalDate readingDate;

    @NotNull(message = "oilVolume is required")
    @PositiveOrZero(message = "oilVolume cannot be negative")
    private Double oilVolume;

    @NotNull(message = "gasVolume is required")
    @PositiveOrZero(message = "gasVolume cannot be negative")
    private Double gasVolume;

    @NotNull(message = "waterVolume is required")
    @PositiveOrZero(message = "waterVolume cannot be negative")
    private Double waterVolume;

    @NotNull(message = "wellId is required")
    private Long wellId;

    private String wellCode;
}
