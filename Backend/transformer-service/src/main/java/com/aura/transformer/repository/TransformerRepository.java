package com.aura.transformer.repository;

import com.aura.transformer.entity.Transformer;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface TransformerRepository extends JpaRepository<Transformer, Long> {
    List<Transformer> findByRegion(String region);
    List<Transformer> findByPoleNo(String poleNo);
    List<Transformer> findByType(String type);
}
