import 'package:flutter/material.dart';

class RendezVous {
  final int id;
  final int clientId;
  final int technicienId;
  final String nomClient;
  final String nomTechnicien;
  final DateTime dateHeure;
  final String motif;
  final String statut; // 'confirme', 'annule', 'en_attente', 'termine'
  final String magasin;
  final String? commentaires;

  RendezVous({
    required this.id,
    required this.clientId,
    required this.technicienId,
    required this.nomClient,
    required this.nomTechnicien,
    required this.dateHeure,
    required this.motif,
    required this.statut,
    required this.magasin,
    this.commentaires,
  });

  factory RendezVous.fromJson(Map<String, dynamic> json) {
    return RendezVous(
      id: json['id'],
      clientId: json['client_id'],
      technicienId: json['technicien_id'],
      nomClient: json['nom_client'],
      nomTechnicien: json['nom_technicien'],
      dateHeure: DateTime.parse(json['date_heure']),
      motif: json['motif'],
      statut: json['statut'],
      magasin: json['magasin'],
      commentaires: json['commentaires'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client_id': clientId,
      'technicien_id': technicienId,
      'nom_client': nomClient,
      'nom_technicien': nomTechnicien,
      'date_heure': dateHeure.toIso8601String(),
      'motif': motif,
      'statut': statut,
      'magasin': magasin,
      'commentaires': commentaires,
    };
  }

  String getStatutLabel() {
    switch (statut) {
      case 'en_attente':
        return 'En attente';
      case 'confirme':
        return 'Confirmé';
      case 'annule':
        return 'Annulé';
      case 'termine':
        return 'Terminé';
      default:
        return 'Statut inconnu';
    }
  }

  Color getStatutColor() {
    switch (statut) {
      case 'en_attente':
        return Colors.orange;
      case 'confirme':
        return Colors.green;
      case 'annule':
        return Colors.red;
      case 'termine':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData getStatutIcon() {
    switch (statut) {
      case 'en_attente':
        return Icons.schedule;
      case 'confirme':
        return Icons.check_circle;
      case 'annule':
        return Icons.cancel;
      case 'termine':
        return Icons.done_all;
      default:
        return Icons.help;
    }
  }
}