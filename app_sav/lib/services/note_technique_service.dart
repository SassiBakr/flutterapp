import '../models/note_technique.dart';

class NoteTechniqueService {
  // Données de test locales
  static final List<NoteTechnique> _notesTest = [
    NoteTechnique(
      id: 1,
      reparationId: 1,
      type: 'diagnostic',
      contenu: 'Problème identifié : Écran LCD fissuré suite à une chute. Tests effectués : Affichage défaillant, tactile non réactif. Solution proposée : Remplacement complet de l\'écran.',
      dateCreation: DateTime(2024, 12, 10, 14, 15),
      technicienId: 1,
      nomTechnicien: 'Sami Karoui',
    ),
    NoteTechnique(
      id: 2,
      reparationId: 1,
      type: 'reparation',
      contenu: 'Étapes réalisées : Démontage du téléphone, retrait de l\'écran endommagé, installation du nouvel écran LCD. Pièces changées : Écran LCD Samsung Galaxy S21. Durée : 45 minutes.',
      dateCreation: DateTime(2024, 12, 10, 15, 30),
      technicienId: 1,
      nomTechnicien: 'Sami Karoui',
    ),
    NoteTechnique(
      id: 3,
      reparationId: 1,
      type: 'test',
      contenu: 'Checklist fonctionnalités : Affichage OK, tactile réactif, luminosité ajustable, capteurs fonctionnels. Test d\'appel réussi, applications s\'ouvrent correctement.',
      dateCreation: DateTime(2024, 12, 10, 16, 0),
      technicienId: 1,
      nomTechnicien: 'Sami Karoui',
    ),
    NoteTechnique(
      id: 4,
      reparationId: 1,
      type: 'recommandation',
      contenu: 'Recommandations : Utiliser une protection d\'écran renforcée. Éviter les chutes. Programmer une vérification annuelle de l\'appareil.',
      dateCreation: DateTime(2024, 12, 10, 16, 15),
      technicienId: 1,
      nomTechnicien: 'Sami Karoui',
    ),
    NoteTechnique(
      id: 5,
      reparationId: 2,
      type: 'diagnostic',
      contenu: 'Ordinateur ne démarre plus. Tests : Alimentation électrique OK, ventilateurs tournent, mais pas d\'affichage. Diagnostic : Problème possible carte mère ou RAM.',
      dateCreation: DateTime(2024, 12, 11, 11, 30),
      technicienId: 2,
      nomTechnicien: 'Ahmed Ben Salah',
    ),
  ];

  // Récupérer toutes les notes d'une réparation
  Future<List<NoteTechnique>> getNotesByReparation(int reparationId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _notesTest.where((note) => note.reparationId == reparationId).toList();
  }

  // Récupérer une note spécifique
  Future<NoteTechnique?> getNoteById(int id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      return _notesTest.firstWhere((note) => note.id == id);
    } catch (e) {
      return null;
    }
  }

  // Créer une nouvelle note
  Future<NoteTechnique> createNote(NoteTechnique note) async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Simuler l'ajout avec un nouvel ID
    final newId = _notesTest.isNotEmpty ? _notesTest.last.id + 1 : 1;
    final newNote = NoteTechnique(
      id: newId,
      reparationId: note.reparationId,
      type: note.type,
      contenu: note.contenu,
      dateCreation: DateTime.now(),
      technicienId: note.technicienId,
      nomTechnicien: note.nomTechnicien,
    );
    _notesTest.add(newNote);
    return newNote;
  }

  // Mettre à jour une note
  Future<NoteTechnique> updateNote(int id, NoteTechnique updatedNote) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final index = _notesTest.indexWhere((note) => note.id == id);
    if (index != -1) {
      final updated = NoteTechnique(
        id: id,
        reparationId: updatedNote.reparationId,
        type: updatedNote.type,
        contenu: updatedNote.contenu,
        dateCreation: _notesTest[index].dateCreation, // Garder la date originale
        technicienId: updatedNote.technicienId,
        nomTechnicien: updatedNote.nomTechnicien,
      );
      _notesTest[index] = updated;
      return updated;
    } else {
      throw Exception('Note non trouvée');
    }
  }

  // Supprimer une note
  Future<void> deleteNote(int id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _notesTest.removeWhere((note) => note.id == id);
  }

  // Récupérer les notes d'un technicien
  Future<List<NoteTechnique>> getNotesByTechnicien(int technicienId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return _notesTest.where((note) => note.technicienId == technicienId).toList();
  }
}