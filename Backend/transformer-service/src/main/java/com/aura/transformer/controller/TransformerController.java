package com.aura.transformer.controller;

import com.aura.transformer.dto.TransformerRequest;
import com.aura.transformer.dto.TransformerResponse;
import com.aura.transformer.service.TransformerService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/transformers")
public class TransformerController {
    
    @Autowired
    private TransformerService transformerService;
    
    @PostMapping
    public ResponseEntity<Map<String, Object>> addTransformer(@Valid @RequestBody TransformerRequest request) {
        TransformerResponse response = transformerService.addTransformer(request);
        Map<String, Object> result = new HashMap<>();
        result.put("message", "Transformer added successfully");
        result.put("transformer", response);
        return ResponseEntity.status(HttpStatus.CREATED).body(result);
    }
    
    @GetMapping
    public ResponseEntity<List<TransformerResponse>> getAllTransformers() {
        List<TransformerResponse> transformers = transformerService.getAllTransformers();
        return ResponseEntity.ok(transformers);
    }
    
    @GetMapping("/{id}")
    public ResponseEntity<TransformerResponse> getTransformerById(@PathVariable Long id) {
        TransformerResponse response = transformerService.getTransformerById(id);
        return ResponseEntity.ok(response);
    }
    
    @GetMapping("/region/{region}")
    public ResponseEntity<List<TransformerResponse>> getTransformersByRegion(@PathVariable String region) {
        List<TransformerResponse> transformers = transformerService.getTransformersByRegion(region);
        return ResponseEntity.ok(transformers);
    }
    
    @GetMapping("/pole/{poleNo}")
    public ResponseEntity<List<TransformerResponse>> getTransformersByPoleNo(@PathVariable String poleNo) {
        List<TransformerResponse> transformers = transformerService.getTransformersByPoleNo(poleNo);
        return ResponseEntity.ok(transformers);
    }
    
    @GetMapping("/type/{type}")
    public ResponseEntity<List<TransformerResponse>> getTransformersByType(@PathVariable String type) {
        List<TransformerResponse> transformers = transformerService.getTransformersByType(type);
        return ResponseEntity.ok(transformers);
    }
    
    @PutMapping("/{id}")
    public ResponseEntity<Map<String, Object>> updateTransformer(
            @PathVariable Long id,
            @Valid @RequestBody TransformerRequest request) {
        TransformerResponse response = transformerService.updateTransformer(id, request);
        Map<String, Object> result = new HashMap<>();
        result.put("message", "Transformer updated successfully");
        result.put("transformer", response);
        return ResponseEntity.ok(result);
    }
    
    @DeleteMapping("/{id}")
    public ResponseEntity<Map<String, String>> deleteTransformer(@PathVariable Long id) {
        transformerService.deleteTransformer(id);
        Map<String, String> result = new HashMap<>();
        result.put("message", "Transformer deleted successfully");
        return ResponseEntity.ok(result);
    }
    
    @ExceptionHandler(RuntimeException.class)
    public ResponseEntity<Map<String, String>> handleRuntimeException(RuntimeException ex) {
        Map<String, String> error = new HashMap<>();
        error.put("error", ex.getMessage());
        return ResponseEntity.status(HttpStatus.NOT_FOUND).body(error);
    }
}
