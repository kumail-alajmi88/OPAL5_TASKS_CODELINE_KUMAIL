package com.redstack.oilgas.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OilFieldDTO {

    private Long id;

    @NotBlank(message = "OilField name is required")
    @Size(max = 100, message = "OilField name must be at most 100 characters")
    private String name;

    @NotBlank(message = "OilField location is required")
    @Size(max = 150, message = "OilField location must be at most 150 characters")
    private String location;

    @NotBlank(message = "OilField region is required")
    @Size(max = 100, message = "OilField region must be at most 100 characters")
    private String region;
}
