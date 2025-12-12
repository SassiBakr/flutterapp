package com.sav.dto;

import com.sav.entity.Reparation;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ReparationDTO {
    private Long id;
    private Long clientId;
    private Long technicienId;
    private String numeroTicket;
    private String typeAppareil;
    private String marque;
    private String modele;
    private String problemeSignale;
    private String diagnostic;
    private String statut;
    private BigDecimal coutEstime;
    private BigDecimal coutFinal;
    private LocalDateTime dateDepot;
    private LocalDateTime dateDebutReparation;
    private LocalDateTime dateFinReparation;
    private LocalDateTime dateRetrait;
    private String commentaires;
    private String nomTechnicien;

    public static ReparationDTO fromEntity(Reparation reparation) {
        return ReparationDTO.builder()
                .id(reparation.getId())
                .clientId(reparation.getClient().getId())
                .technicienId(reparation.getTechnicien() != null ? reparation.getTechnicien().getId() : null)
                .numeroTicket(reparation.getNumeroTicket())
                .typeAppareil(reparation.getTypeAppareil())
                .marque(reparation.getMarque())
                .modele(reparation.getModele())
                .problemeSignale(reparation.getProblemeSignale())
                .diagnostic(reparation.getDiagnostic())
                .statut(reparation.getStatut().name().toLowerCase())
                .coutEstime(reparation.getCoutEstime())
                .coutFinal(reparation.getCoutFinal())
                .dateDepot(reparation.getDateDepot())
                .dateDebutReparation(reparation.getDateDebutReparation())
                .dateFinReparation(reparation.getDateFinReparation())
                .dateRetrait(reparation.getDateRetrait())
                .commentaires(reparation.getCommentaires())
                .nomTechnicien(reparation.getTechnicien() != null ? 
                        reparation.getTechnicien().getPrenom() + " " + reparation.getTechnicien().getNom() : 
                        "Non assigné")
                .build();
    }
}
