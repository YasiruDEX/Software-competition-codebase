package com.aura.protected_service.controller;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/protected")
public class ProtectedController {
    
    @GetMapping("/data")
    public ResponseEntity<Map<String, Object>> getProtectedData(
            @RequestHeader(value = "X-User-Username", required = false) String username,
            @RequestHeader(value = "X-User-Role", required = false) String role) {
        
        Map<String, Object> response = new HashMap<>();
        response.put("message", "This is protected data");
        response.put("username", username);
        response.put("role", role);
        response.put("timestamp", System.currentTimeMillis());
        
        return ResponseEntity.ok(response);
    }
    
    @GetMapping("/user-info")
    public ResponseEntity<Map<String, String>> getUserInfo(
            @RequestHeader(value = "X-User-Username", required = false) String username,
            @RequestHeader(value = "X-User-Role", required = false) String role) {
        
        Map<String, String> response = new HashMap<>();
        response.put("username", username);
        response.put("role", role);
        
        return ResponseEntity.ok(response);
    }
    
    @PostMapping("/action")
    public ResponseEntity<Map<String, String>> performAction(
            @RequestHeader(value = "X-User-Username", required = false) String username,
            @RequestBody Map<String, Object> request) {
        
        Map<String, String> response = new HashMap<>();
        response.put("status", "success");
        response.put("message", "Action performed by " + username);
        response.put("action", request.get("action").toString());
        
        return ResponseEntity.ok(response);
    }
}
