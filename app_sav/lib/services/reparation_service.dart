import '../models/reparation.dart';

class ReparationService {
  // Données de test locales
  static final List<Reparation> _reparationsTest = [
    Reparation(
      id: 1,
      clientId: 1,
      numeroTicket: 'TKT-2024-001',
      typeAppareil: 'Smartphone',
      marque: 'Samsung',
      modele: 'Galaxy S21',
      problemeSignale: 'Écran cassé suite à une chute',
      diagnostic: 'Remplacement écran LCD nécessaire',
      statut: 'en_cours',
      coutEstime: 180.00,
      coutFinal: 0.00,
      dateDepot: DateTime(2024, 12, 10, 9, 30),
      dateDebutReparation: DateTime(2024, 12, 10, 14, 0),
      nomTechnicien: 'Sami Karoui',
    ),
    Reparation(
      id: 2,
      clientId: 1,
      numeroTicket: 'TKT-2024-002',
      typeAppareil: 'Ordinateur portable',
      marque: 'Dell',
      modele: 'Latitude 5420',
      problemeSignale: 'Ne démarre plus',
      diagnostic: 'Diagnostic en cours',
      statut: 'en_attente',
      coutEstime: 150.00,
      coutFinal: 0.00,
      dateDepot: DateTime(2024, 12, 11, 11, 0),
      nomTechnicien: 'Non assigné',
    ),
    Reparation(
      id: 3,
      clientId: 1,
      numeroTicket: 'TKT-2024-003',
      typeAppareil: 'Smartphone',
      marque: 'Apple',
      modele: 'iPhone 12',
      problemeSignale: 'Batterie se décharge rapidement',
      diagnostic: 'Remplacement batterie effectué',
      statut: 'prete',
      coutEstime: 120.00,
      coutFinal: 120.00,
      dateDepot: DateTime(2024, 11, 15, 10, 0),
      dateDebutReparation: DateTime(2024, 11, 15, 14, 30),
      dateFinReparation: DateTime(2024, 11, 16, 16, 0),
      nomTechnicien: 'Sami Karoui',
    ),
  ];

  // Récupérer les réparations en cours du client
  Future<List<Reparation>> getReparationsEnCours(int clientId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _reparationsTest
        .where((r) => r.clientId == clientId && r.statut == 'en_cours')
        .toList();
  }

  // Récupérer l'historique complet des réparations du client
  Future<List<Reparation>> getHistorique(int clientId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _reparationsTest.where((r) => r.clientId == clientId).toList();
  }

  // Récupérer une réparation spécifique par son ID
  Future<Reparation?> getReparationById(int id, int clientId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return _reparationsTest.firstWhere(
      (r) => r.id == id && r.clientId == clientId,
      orElse: () => throw Exception('Réparation non trouvée'),
    );
  }

  // Rechercher dans l'historique
  Future<List<Reparation>> rechercherHistorique(
    int clientId,
    String? numeroTicket,
    String? statut,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    var resultats = _reparationsTest.where((r) => r.clientId == clientId);
    
    if (numeroTicket != null && numeroTicket.isNotEmpty) {
      resultats = resultats.where(
        (r) => r.numeroTicket.toLowerCase().contains(numeroTicket.toLowerCase()),
      );
    }
    
    if (statut != null && statut.isNotEmpty) {
      resultats = resultats.where((r) => r.statut == statut);
    }
    
    return resultats.toList();
  }
}