package com.sav.repository;

import com.sav.entity.Reparation;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ReparationRepository extends JpaRepository<Reparation, Long> {
    List<Reparation> findByClientId(Long clientId);

    List<Reparation> findByClientIdAndStatut(Long clientId, Reparation.StatutReparation statut);

    List<Reparation> findByNumeroTicket(String numeroTicket);

    @Query("SELECT r FROM Reparation r WHERE r.client.id = :clientId AND r.statut = :statut ORDER BY r.dateDepot DESC")
    List<Reparation> findReparationsEnCours(@Param("clientId") Long clientId, @Param("statut") Reparation.StatutReparation statut);

    @Query("SELECT r FROM Reparation r WHERE r.client.id = :clientId ORDER BY r.dateDepot DESC")
    List<Reparation> findHistorique(@Param("clientId") Long clientId);
}
