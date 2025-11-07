package com.aura.transformer.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Data
@NoArgsConstructor
@AllArgsConstructor
public class TransformerResponse {
    private Long id;
    private String poleNo;
    private String location;
    private String type;
    private String region;
    private LocalDate addedDate;
}
