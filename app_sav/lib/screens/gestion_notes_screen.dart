import 'package:flutter/material.dart';
import '../models/note_technique.dart';
import '../models/reparation.dart';
import '../services/note_technique_service.dart';
import '../services/reparation_service.dart';
import '../widgets/note_card.dart';

class GestionNotesScreen extends StatefulWidget {
  final int technicienId;
  final String nomTechnicien;

  const GestionNotesScreen({
    Key? key,
    required this.technicienId,
    required this.nomTechnicien,
  }) : super(key: key);

  @override
  State<GestionNotesScreen> createState() => _GestionNotesScreenState();
}

class _GestionNotesScreenState extends State<GestionNotesScreen> {
  final NoteTechniqueService _noteService = NoteTechniqueService();
  final ReparationService _reparationService = ReparationService();
  List<NoteTechnique> _notes = [];
  List<Reparation> _reparations = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedFilter = 'toutes'; // 'toutes', 'diagnostic', 'reparation', 'test', 'recommandation'

  @override
  void initState() {
    super.initState();
    _chargerDonnees();
  }

  Future<void> _chargerDonnees() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final notes = await _noteService.getNotesByTechnicien(widget.technicienId);
      final reparations = await _reparationService.getHistorique(1); // Pour l'exemple, on prend les réparations du client 1
      setState(() {
        _notes = notes;
        _reparations = reparations;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  List<NoteTechnique> get _notesFiltrees {
    if (_selectedFilter == 'toutes') {
      return _notes;
    }
    return _notes.where((note) => note.type == _selectedFilter).toList();
  }

  Reparation? _getReparationById(int id) {
    try {
      return _reparations.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  void _ajouterNote() {
    // Navigation vers écran d'ajout de note
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AjouterNoteScreen(
          technicienId: widget.technicienId,
          nomTechnicien: widget.nomTechnicien,
          reparations: _reparations,
          onNoteAjoutee: _chargerDonnees,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Notes'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _ajouterNote,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(_errorMessage!),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _chargerDonnees,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Filtres
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.grey[100],
                      child: Row(
                        children: [
                          const Text(
                            'Filtrer par type :',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  FilterChip(
                                    label: const Text('Toutes'),
                                    selected: _selectedFilter == 'toutes',
                                    onSelected: (selected) {
                                      setState(() {
                                        _selectedFilter = 'toutes';
                                      });
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  FilterChip(
                                    label: const Text('Diagnostic'),
                                    selected: _selectedFilter == 'diagnostic',
                                    onSelected: (selected) {
                                      setState(() {
                                        _selectedFilter = 'diagnostic';
                                      });
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  FilterChip(
                                    label: const Text('Réparation'),
                                    selected: _selectedFilter == 'reparation',
                                    onSelected: (selected) {
                                      setState(() {
                                        _selectedFilter = 'reparation';
                                      });
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  FilterChip(
                                    label: const Text('Test'),
                                    selected: _selectedFilter == 'test',
                                    onSelected: (selected) {
                                      setState(() {
                                        _selectedFilter = 'test';
                                      });
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  FilterChip(
                                    label: const Text('Recommandation'),
                                    selected: _selectedFilter == 'recommandation',
                                    onSelected: (selected) {
                                      setState(() {
                                        _selectedFilter = 'recommandation';
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Liste des notes
                    Expanded(
                      child: _notesFiltrees.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.note,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Aucune note trouvée',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _selectedFilter == 'toutes'
                                        ? 'Créez votre première note technique'
                                        : 'Aucune note de ce type',
                                    style: TextStyle(
                                      color: Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _notesFiltrees.length,
                              itemBuilder: (context, index) {
                                final note = _notesFiltrees[index];
                                final reparation = _getReparationById(note.reparationId);
                                return GestureDetector(
                                  onTap: () {
                                    // Navigation vers détail de la note
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => DetailNoteScreen(
                                          note: note,
                                          reparation: reparation,
                                          onNoteModifiee: _chargerDonnees,
                                        ),
                                      ),
                                    );
                                  },
                                  child: NoteCard(
                                    note: note,
                                    reparation: reparation,
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}

// Écran d'ajout de note (à créer séparément)
class AjouterNoteScreen extends StatelessWidget {
  final int technicienId;
  final String nomTechnicien;
  final List<Reparation> reparations;
  final VoidCallback onNoteAjoutee;

  const AjouterNoteScreen({
    Key? key,
    required this.technicienId,
    required this.nomTechnicien,
    required this.reparations,
    required this.onNoteAjoutee,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ajouter une Note'),
      ),
      body: const Center(
        child: Text('Écran d\'ajout de note à implémenter'),
      ),
    );
  }
}

// Écran de détail de note (à créer séparément)
class DetailNoteScreen extends StatelessWidget {
  final NoteTechnique note;
  final Reparation? reparation;
  final VoidCallback onNoteModifiee;

  const DetailNoteScreen({
    Key? key,
    required this.note,
    this.reparation,
    required this.onNoteModifiee,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail de la Note'),
      ),
      body: const Center(
        child: Text('Écran de détail de note à implémenter'),
      ),
    );
  }
}