import 'package:flutter/material.dart';

class NoteTechnique {
  final int id;
  final int reparationId;
  final String type; // 'diagnostic', 'reparation', 'test', 'recommandation'
  final String contenu;
  final DateTime dateCreation;
  final int technicienId;
  final String nomTechnicien;

  NoteTechnique({
    required this.id,
    required this.reparationId,
    required this.type,
    required this.contenu,
    required this.dateCreation,
    required this.technicienId,
    required this.nomTechnicien,
  });

  factory NoteTechnique.fromJson(Map<String, dynamic> json) {
    return NoteTechnique(
      id: json['id'],
      reparationId: json['reparation_id'],
      type: json['type'],
      contenu: json['contenu'],
      dateCreation: DateTime.parse(json['date_creation']),
      technicienId: json['technicien_id'],
      nomTechnicien: json['nom_technicien'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reparation_id': reparationId,
      'type': type,
      'contenu': contenu,
      'date_creation': dateCreation.toIso8601String(),
      'technicien_id': technicienId,
      'nom_technicien': nomTechnicien,
    };
  }

  String getTypeLabel() {
    switch (type) {
      case 'diagnostic':
        return 'Note de Diagnostic';
      case 'reparation':
        return 'Note de Réparation';
      case 'test':
        return 'Note de Test';
      case 'recommandation':
        return 'Recommandation Client';
      default:
        return 'Note';
    }
  }

  IconData getTypeIcon() {
    switch (type) {
      case 'diagnostic':
        return Icons.search;
      case 'reparation':
        return Icons.build;
      case 'test':
        return Icons.checklist;
      case 'recommandation':
        return Icons.lightbulb;
      default:
        return Icons.note;
    }
  }
}