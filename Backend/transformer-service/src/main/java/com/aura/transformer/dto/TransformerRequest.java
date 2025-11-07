package com.aura.transformer.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class TransformerRequest {
    
    @NotBlank(message = "Pole number is required")
    private String poleNo;
    
    @NotBlank(message = "Location is required")
    private String location;
    
    @NotBlank(message = "Type is required")
    private String type;
    
    @NotBlank(message = "Region is required")
    private String region;
    
    private LocalDate addedDate;
}
