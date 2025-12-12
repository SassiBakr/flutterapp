import '../models/rendez_vous.dart';

class RendezVousService {
  // Données de test locales
  static final List<RendezVous> _rendezVousTest = [
    RendezVous(
      id: 1,
      clientId: 1,
      technicienId: 1,
      nomClient: 'Mohamed Ali',
      nomTechnicien: 'Sami Karoui',
      dateHeure: DateTime(2024, 12, 12, 10, 0),
      motif: 'Réparation écran Samsung Galaxy S21',
      statut: 'confirme',
      magasin: 'Centre Ville Tunis',
    ),
    RendezVous(
      id: 2,
      clientId: 2,
      technicienId: 1,
      nomClient: 'Fatma Ben Ahmed',
      nomTechnicien: 'Sami Karoui',
      dateHeure: DateTime(2024, 12, 12, 14, 30),
      motif: 'Diagnostic ordinateur portable',
      statut: 'confirme',
      magasin: 'Centre Ville Tunis',
    ),
    RendezVous(
      id: 3,
      clientId: 3,
      technicienId: 2,
      nomClient: 'Ahmed Mansour',
      nomTechnicien: 'Ahmed Ben Salah',
      dateHeure: DateTime(2024, 12, 13, 9, 0),
      motif: 'Remplacement batterie iPhone',
      statut: 'en_attente',
      magasin: 'Lac Tunis',
    ),
    RendezVous(
      id: 4,
      clientId: 1,
      technicienId: 1,
      nomClient: 'Mohamed Ali',
      nomTechnicien: 'Sami Karoui',
      dateHeure: DateTime(2024, 12, 15, 11, 0),
      motif: 'Récupération Samsung Galaxy S21',
      statut: 'confirme',
      magasin: 'Centre Ville Tunis',
    ),
  ];

  // Récupérer les rendez-vous d'un technicien
  Future<List<RendezVous>> getRendezVousByTechnicien(int technicienId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _rendezVousTest.where((rdv) => rdv.technicienId == technicienId).toList();
  }

  // Récupérer les rendez-vous d'un client
  Future<List<RendezVous>> getRendezVousByClient(int clientId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _rendezVousTest.where((rdv) => rdv.clientId == clientId).toList();
  }

  // Récupérer un rendez-vous spécifique
  Future<RendezVous?> getRendezVousById(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _rendezVousTest.firstWhere((rdv) => rdv.id == id);
    } catch (e) {
      return null;
    }
  }

  // Créer un nouveau rendez-vous
  Future<RendezVous> createRendezVous(RendezVous rdv) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final newId = _rendezVousTest.isNotEmpty ? _rendezVousTest.last.id + 1 : 1;
    final newRdv = RendezVous(
      id: newId,
      clientId: rdv.clientId,
      technicienId: rdv.technicienId,
      nomClient: rdv.nomClient,
      nomTechnicien: rdv.nomTechnicien,
      dateHeure: rdv.dateHeure,
      motif: rdv.motif,
      statut: rdv.statut,
      magasin: rdv.magasin,
      commentaires: rdv.commentaires,
    );
    _rendezVousTest.add(newRdv);
    return newRdv;
  }

  // Mettre à jour un rendez-vous
  Future<RendezVous> updateRendezVous(int id, RendezVous updatedRdv) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _rendezVousTest.indexWhere((rdv) => rdv.id == id);
    if (index != -1) {
      final updated = RendezVous(
        id: id,
        clientId: updatedRdv.clientId,
        technicienId: updatedRdv.technicienId,
        nomClient: updatedRdv.nomClient,
        nomTechnicien: updatedRdv.nomTechnicien,
        dateHeure: updatedRdv.dateHeure,
        motif: updatedRdv.motif,
        statut: updatedRdv.statut,
        magasin: updatedRdv.magasin,
        commentaires: updatedRdv.commentaires,
      );
      _rendezVousTest[index] = updated;
      return updated;
    } else {
      throw Exception('Rendez-vous non trouvé');
    }
  }

  // Supprimer un rendez-vous
  Future<void> deleteRendezVous(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _rendezVousTest.removeWhere((rdv) => rdv.id == id);
  }

  // Confirmer un rendez-vous
  Future<RendezVous> confirmerRendezVous(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _rendezVousTest.indexWhere((rdv) => rdv.id == id);
    if (index != -1) {
      final rdv = _rendezVousTest[index];
      final updated = RendezVous(
        id: rdv.id,
        clientId: rdv.clientId,
        technicienId: rdv.technicienId,
        nomClient: rdv.nomClient,
        nomTechnicien: rdv.nomTechnicien,
        dateHeure: rdv.dateHeure,
        motif: rdv.motif,
        statut: 'confirme',
        magasin: rdv.magasin,
        commentaires: rdv.commentaires,
      );
      _rendezVousTest[index] = updated;
      return updated;
    } else {
      throw Exception('Rendez-vous non trouvé');
    }
  }

  // Annuler un rendez-vous
  Future<RendezVous> annulerRendezVous(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _rendezVousTest.indexWhere((rdv) => rdv.id == id);
    if (index != -1) {
      final rdv = _rendezVousTest[index];
      final updated = RendezVous(
        id: rdv.id,
        clientId: rdv.clientId,
        technicienId: rdv.technicienId,
        nomClient: rdv.nomClient,
        nomTechnicien: rdv.nomTechnicien,
        dateHeure: rdv.dateHeure,
        motif: rdv.motif,
        statut: 'annule',
        magasin: rdv.magasin,
        commentaires: rdv.commentaires,
      );
      _rendezVousTest[index] = updated;
      return updated;
    } else {
      throw Exception('Rendez-vous non trouvé');
    }
  }
}