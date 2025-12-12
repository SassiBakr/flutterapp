import 'package:flutter/material.dart';

class Reparation {
  final int id;
  final int clientId;
  final String numeroTicket;
  final String typeAppareil;
  final String marque;
  final String modele;
  final String problemeSignale;
  final String diagnostic;
  final String statut; // 'en_attente', 'en_cours', 'terminee', 'prete'
  final double coutEstime;
  final double coutFinal;
  final DateTime dateDepot;
  final DateTime? dateDebutReparation;
  final DateTime? dateFinReparation;
  final DateTime? dateRetrait;
  final String? commentaires;
  final String nomTechnicien;

  Reparation({
    required this.id,
    required this.clientId,
    required this.numeroTicket,
    required this.typeAppareil,
    required this.marque,
    required this.modele,
    required this.problemeSignale,
    required this.diagnostic,
    required this.statut,
    required this.coutEstime,
    required this.coutFinal,
    required this.dateDepot,
    this.dateDebutReparation,
    this.dateFinReparation,
    this.dateRetrait,
    this.commentaires,
    required this.nomTechnicien,
  });

  factory Reparation.fromJson(Map<String, dynamic> json) {
    return Reparation(
      id: json['id'],
      clientId: json['client_id'],
      numeroTicket: json['numero_ticket'],
      typeAppareil: json['type_appareil'],
      marque: json['marque'],
      modele: json['modele'],
      problemeSignale: json['probleme_signale'],
      diagnostic: json['diagnostic'] ?? '',
      statut: json['statut'],
      coutEstime: double.parse(json['cout_estime'].toString()),
      coutFinal: double.parse(json['cout_final'].toString()),
      dateDepot: DateTime.parse(json['date_depot']),
      dateDebutReparation: json['date_debut_reparation'] != null
          ? DateTime.parse(json['date_debut_reparation'])
          : null,
      dateFinReparation: json['date_fin_reparation'] != null
          ? DateTime.parse(json['date_fin_reparation'])
          : null,
      dateRetrait: json['date_retrait'] != null
          ? DateTime.parse(json['date_retrait'])
          : null,
      commentaires: json['commentaires'],
      nomTechnicien: json['nom_technicien'] ?? 'Non assigné',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'numero_ticket': numeroTicket,
      'type_appareil': typeAppareil,
      'marque': marque,
      'modele': modele,
      'probleme_signale': problemeSignale,
      'diagnostic': diagnostic,
      'statut': statut,
      'cout_estime': coutEstime,
      'cout_final': coutFinal,
      'date_depot': dateDepot.toIso8601String(),
      'date_debut_reparation': dateDebutReparation?.toIso8601String(),
      'date_fin_reparation': dateFinReparation?.toIso8601String(),
      'date_retrait': dateRetrait?.toIso8601String(),
      'commentaires': commentaires,
      'nom_technicien': nomTechnicien,
    };
  }

  String getStatutLabel() {
    switch (statut) {
      case 'en_attente':
        return 'En attente';
      case 'en_cours':
        return 'En cours de réparation';
      case 'terminee':
        return 'Réparation terminée';
      case 'prete':
        return 'Prête à récupérer';
      default:
        return 'Statut inconnu';
    }
  }

  Color getStatutColor() {
    switch (statut) {
      case 'en_attente':
        return Colors.orange;
      case 'en_cours':
        return Colors.blue;
      case 'terminee':
        return Colors.green;
      case 'prete':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}