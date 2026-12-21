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
public class RigDTO {

    private Long id;

    @NotBlank(message = "Rig name is required")
    @Size(max = 100, message = "Rig name must be at most 100 characters")
    private String name;

    @NotBlank(message = "Rig model is required")
    @Size(max = 100, message = "Rig model must be at most 100 characters")
    private String model;

    @NotNull(message = "Rig capacity is required")
    @Positive(message = "Rig capacity must be positive")
    private Double capacity;

    @NotNull(message = "contractorId is required")
    private Long contractorId;

    private String contractorName;
}
