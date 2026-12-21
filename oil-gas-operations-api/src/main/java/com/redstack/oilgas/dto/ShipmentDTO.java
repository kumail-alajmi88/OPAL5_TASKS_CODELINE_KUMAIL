package com.redstack.oilgas.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PastOrPresent;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ShipmentDTO {

    private Long id;

    @NotNull(message = "shipmentDate is required")
    @PastOrPresent(message = "shipmentDate cannot be in the future")
    private LocalDate shipmentDate;

    @NotNull(message = "volume is required")
    @Positive(message = "volume must be positive")
    private Double volume;

    @NotBlank(message = "destination is required")
    @Size(max = 150, message = "destination must be at most 150 characters")
    private String destination;

    @NotBlank(message = "status is required")
    @Size(max = 30, message = "status must be at most 30 characters")
    private String status;

    @NotNull(message = "storageTankId is required")
    private Long storageTankId;

    private String tankCode;

    @NotNull(message = "customerId is required")
    private Long customerId;

    private String customerName;
}
