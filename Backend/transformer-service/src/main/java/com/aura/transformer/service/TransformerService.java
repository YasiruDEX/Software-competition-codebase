package com.aura.transformer.service;

import com.aura.transformer.dto.TransformerRequest;
import com.aura.transformer.dto.TransformerResponse;
import com.aura.transformer.entity.Transformer;
import com.aura.transformer.repository.TransformerRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class TransformerService {
    
    @Autowired
    private TransformerRepository transformerRepository;
    
    public TransformerResponse addTransformer(TransformerRequest request) {
        Transformer transformer = new Transformer();
        transformer.setPoleNo(request.getPoleNo());
        transformer.setLocation(request.getLocation());
        transformer.setType(request.getType());
        transformer.setRegion(request.getRegion());
        transformer.setAddedDate(request.getAddedDate() != null ? request.getAddedDate() : LocalDate.now());
        
        Transformer saved = transformerRepository.save(transformer);
        return mapToResponse(saved);
    }
    
    public List<TransformerResponse> getAllTransformers() {
        return transformerRepository.findAll()
                .stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }
    
    public TransformerResponse getTransformerById(Long id) {
        Transformer transformer = transformerRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Transformer not found with id: " + id));
        return mapToResponse(transformer);
    }
    
    public List<TransformerResponse> getTransformersByRegion(String region) {
        return transformerRepository.findByRegion(region)
                .stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }
    
    public List<TransformerResponse> getTransformersByPoleNo(String poleNo) {
        return transformerRepository.findByPoleNo(poleNo)
                .stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }
    
    public List<TransformerResponse> getTransformersByType(String type) {
        return transformerRepository.findByType(type)
                .stream()
                .map(this::mapToResponse)
                .collect(Collectors.toList());
    }
    
    public TransformerResponse updateTransformer(Long id, TransformerRequest request) {
        Transformer transformer = transformerRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Transformer not found with id: " + id));
        
        transformer.setPoleNo(request.getPoleNo());
        transformer.setLocation(request.getLocation());
        transformer.setType(request.getType());
        transformer.setRegion(request.getRegion());
        if (request.getAddedDate() != null) {
            transformer.setAddedDate(request.getAddedDate());
        }
        
        Transformer updated = transformerRepository.save(transformer);
        return mapToResponse(updated);
    }
    
    public void deleteTransformer(Long id) {
        if (!transformerRepository.existsById(id)) {
            throw new RuntimeException("Transformer not found with id: " + id);
        }
        transformerRepository.deleteById(id);
    }
    
    private TransformerResponse mapToResponse(Transformer transformer) {
        return new TransformerResponse(
                transformer.getId(),
                transformer.getPoleNo(),
                transformer.getLocation(),
                transformer.getType(),
                transformer.getRegion(),
                transformer.getAddedDate()
        );
    }
}
