package com.redstack.oilgas.dto;

import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AssignRigRequest {

    @NotNull(message = "wellId is required")
    private Long wellId;

    @NotNull(message = "rigId is required")
    private Long rigId;
}
