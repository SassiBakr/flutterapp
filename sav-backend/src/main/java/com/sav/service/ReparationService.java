package com.sav.service;

import com.sav.dto.ReparationDTO;
import com.sav.entity.Client;
import com.sav.entity.Reparation;
import com.sav.repository.ClientRepository;
import com.sav.repository.ReparationRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ReparationService {
    private final ReparationRepository reparationRepository;
    private final ClientRepository clientRepository;

    public List<ReparationDTO> getReparationsEnCours(Long clientId) {
        return reparationRepository
                .findReparationsEnCours(clientId, Reparation.StatutReparation.EN_COURS)
                .stream()
                .map(ReparationDTO::fromEntity)
                .collect(Collectors.toList());
    }

    public List<ReparationDTO> getHistorique(Long clientId) {
        return reparationRepository
                .findHistorique(clientId)
                .stream()
                .map(ReparationDTO::fromEntity)
                .collect(Collectors.toList());
    }

    public ReparationDTO getReparationById(Long id, Long clientId) {
        Reparation reparation = reparationRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Réparation non trouvée"));
        
        if (!reparation.getClient().getId().equals(clientId)) {
            throw new RuntimeException("Accès non autorisé");
        }
        
        return ReparationDTO.fromEntity(reparation);
    }

    public List<ReparationDTO> searchHistorique(Long clientId, String numeroTicket, String statut) {
        List<Reparation> reparations = reparationRepository.findHistorique(clientId);
        
        return reparations.stream()
                .filter(r -> numeroTicket == null || r.getNumeroTicket().toLowerCase().contains(numeroTicket.toLowerCase()))
                .filter(r -> statut == null || r.getStatut().name().equalsIgnoreCase(statut))
                .map(ReparationDTO::fromEntity)
                .collect(Collectors.toList());
    }

    public ReparationDTO createReparation(ReparationDTO dto) {
        Client client = clientRepository.findById(dto.getClientId())
                .orElseThrow(() -> new RuntimeException("Client non trouvé"));
        
        Reparation reparation = new Reparation();
        reparation.setClient(client);
        reparation.setNumeroTicket(dto.getNumeroTicket());
        reparation.setTypeAppareil(dto.getTypeAppareil());
        reparation.setMarque(dto.getMarque());
        reparation.setModele(dto.getModele());
        reparation.setProblemeSignale(dto.getProblemeSignale());
        reparation.setDiagnostic(dto.getDiagnostic());
        reparation.setStatut(Reparation.StatutReparation.valueOf(dto.getStatut().toUpperCase()));
        reparation.setCoutEstime(dto.getCoutEstime());
        
        Reparation saved = reparationRepository.save(reparation);
        return ReparationDTO.fromEntity(saved);
    }
}
