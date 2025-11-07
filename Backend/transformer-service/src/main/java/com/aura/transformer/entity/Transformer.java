package com.aura.transformer.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Entity
@Table(name = "transformers")
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Transformer {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Column(nullable = false)
    private String poleNo;
    
    @Column(nullable = false)
    private String location;
    
    @Column(nullable = false)
    private String type;
    
    @Column(nullable = false)
    private String region;
    
    @Column(nullable = false)
    private LocalDate addedDate;
    
    @PrePersist
    protected void onCreate() {
        if (addedDate == null) {
            addedDate = LocalDate.now();
        }
    }
}
