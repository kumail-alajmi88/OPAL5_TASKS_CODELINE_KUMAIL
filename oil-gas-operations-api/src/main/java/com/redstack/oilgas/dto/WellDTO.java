package com.redstack.oilgas.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class WellDTO {

    private Long id;

    @NotBlank(message = "Well code is required")
    @Size(max = 50, message = "Well code must be at most 50 characters")
    private String wellCode;

    @NotNull(message = "Well depth is required")
    @Positive(message = "Well depth must be positive")
    private Double depth;

    @NotBlank(message = "Well type is required")
    @Size(max = 50, message = "Well type must be at most 50 characters")
    private String type;

    @NotBlank(message = "Well status is required")
    @Size(max = 30, message = "Well status must be at most 30 characters")
    private String status;

    @NotNull(message = "oilFieldId is required")
    private Long oilFieldId;

    private String oilFieldName;

    private Long rigId;

    private String rigName;
}
