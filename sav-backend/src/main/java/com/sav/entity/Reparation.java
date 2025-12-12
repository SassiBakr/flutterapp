package com.sav.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "reparations", indexes = {
        @Index(name = "idx_client", columnList = "client_id"),
        @Index(name = "idx_statut", columnList = "statut"),
        @Index(name = "idx_ticket", columnList = "numero_ticket")
})
@Data
@NoArgsConstructor
@AllArgsConstructor
public class Reparation {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "client_id", nullable = false)
    private Client client;

    @ManyToOne
    @JoinColumn(name = "technicien_id")
    private Technicien technicien;

    @Column(nullable = false, unique = true, length = 50)
    private String numeroTicket;

    @Column(nullable = false, length = 100)
    private String typeAppareil;

    @Column(nullable = false, length = 100)
    private String marque;

    @Column(nullable = false, length = 100)
    private String modele;

    @Column(nullable = false, columnDefinition = "TEXT")
    private String problemeSignale;

    @Column(columnDefinition = "TEXT")
    private String diagnostic;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private StatutReparation statut = StatutReparation.EN_ATTENTE;

    @Column(precision = 10, scale = 2)
    private BigDecimal coutEstime = BigDecimal.ZERO;

    @Column(precision = 10, scale = 2)
    private BigDecimal coutFinal = BigDecimal.ZERO;

    @Column(nullable = false)
    private LocalDateTime dateDepot;

    @Column
    private LocalDateTime dateDebutReparation;

    @Column
    private LocalDateTime dateFinReparation;

    @Column
    private LocalDateTime dateRetrait;

    @Column(columnDefinition = "TEXT")
    private String commentaires;

    @PrePersist
    protected void onCreate() {
        if (dateDepot == null) {
            dateDepot = LocalDateTime.now();
        }
    }

    public enum StatutReparation {
        EN_ATTENTE,
        EN_COURS,
        TERMINEE,
        PRETE,
        LIVREE
    }
}
