package com.sav.controller;

import com.sav.dto.ReparationDTO;
import com.sav.service.ReparationService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/reparations")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class ReparationController {
    private final ReparationService reparationService;

    @GetMapping("/en-cours")
    public ResponseEntity<Map<String, Object>> getReparationsEnCours(
            @RequestParam Long clientId) {
        try {
            List<ReparationDTO> reparations = reparationService.getReparationsEnCours(clientId);
            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("data", reparations);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }

    @GetMapping("/historique")
    public ResponseEntity<Map<String, Object>> getHistorique(
            @RequestParam Long clientId,
            @RequestParam(required = false) String numeroTicket,
            @RequestParam(required = false) String statut) {
        try {
            List<ReparationDTO> reparations;
            
            if (numeroTicket != null || statut != null) {
                reparations = reparationService.searchHistorique(clientId, numeroTicket, statut);
            } else {
                reparations = reparationService.getHistorique(clientId);
            }
            
            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("data", reparations);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }

    @GetMapping("/{id}")
    public ResponseEntity<Map<String, Object>> getReparationById(
            @PathVariable Long id,
            @RequestParam Long clientId) {
        try {
            ReparationDTO reparation = reparationService.getReparationById(id, clientId);
            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("data", reparation);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }

    @PostMapping
    public ResponseEntity<Map<String, Object>> createReparation(
            @RequestBody ReparationDTO dto) {
        try {
            ReparationDTO created = reparationService.createReparation(dto);
            Map<String, Object> response = new HashMap<>();
            response.put("success", true);
            response.put("data", created);
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            Map<String, Object> response = new HashMap<>();
            response.put("success", false);
            response.put("message", e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }
}
