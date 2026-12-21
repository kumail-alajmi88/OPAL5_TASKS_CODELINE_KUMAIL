package com.redstack.oilgas.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import jakarta.validation.constraints.Email;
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
public class ContractorDTO {

    private Long id;

    @NotBlank(message = "Contractor name is required")
    @Size(max = 100, message = "Contractor name must be at most 100 characters")
    private String name;

    @JsonProperty(access = JsonProperty.Access.WRITE_ONLY)
    @NotBlank(message = "Contractor email is required")
    @Email(message = "Contractor email must be valid")
    @Size(max = 150, message = "Contractor email must be at most 150 characters")
    private String email;

    @JsonProperty(access = JsonProperty.Access.WRITE_ONLY)
    @NotBlank(message = "Contractor phoneNumber is required")
    @Size(max = 30, message = "Contractor phoneNumber must be at most 30 characters")
    private String phoneNumber;

    @NotBlank(message = "Contractor country is required")
    @Size(max = 80, message = "Contractor country must be at most 80 characters")
    private String country;
}
