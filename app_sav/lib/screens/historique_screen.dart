import 'package:flutter/material.dart';
import '../models/reparation.dart';
import '../services/reparation_service.dart';
import '../widgets/reparation_card.dart';
import '../utils/date_utils.dart';

class HistoriqueScreen extends StatefulWidget {
  final int clientId;

  const HistoriqueScreen({
    Key? key,
    required this.clientId,
  }) : super(key: key);

  @override
  State<HistoriqueScreen> createState() => _HistoriqueScreenState();
}

class _HistoriqueScreenState extends State<HistoriqueScreen> {
  final ReparationService _service = ReparationService();
  final TextEditingController _searchController = TextEditingController();
  
  List<Reparation> _reparations = [];
  List<Reparation> _reparationsFiltrees = [];
  bool _isLoading = true;
  String? _errorMessage;
  String? _filtreStatut;
  
  final List<Map<String, String>> _statutsDisponibles = [
    {'value': '', 'label': 'Tous'},
    {'value': 'en_attente', 'label': 'En attente'},
    {'value': 'en_cours', 'label': 'En cours'},
    {'value': 'terminee', 'label': 'Terminée'},
    {'value': 'prete', 'label': 'Prête'},
  ];

  @override
  void initState() {
    super.initState();
    _chargerHistorique();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _chargerHistorique() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final reparations = await _service.getHistorique(widget.clientId);
      setState(() {
        _reparations = reparations;
        _appliquerFiltres();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _appliquerFiltres() {
    List<Reparation> resultats = List.from(_reparations);
    
    // Filtrer par statut
    if (_filtreStatut != null && _filtreStatut!.isNotEmpty) {
      resultats = resultats.where((r) => r.statut == _filtreStatut).toList();
    }
    
    // Filtrer par recherche
    String recherche = _searchController.text.toLowerCase();
    if (recherche.isNotEmpty) {
      resultats = resultats.where((r) =>
        r.numeroTicket.toLowerCase().contains(recherche) ||
        r.typeAppareil.toLowerCase().contains(recherche) ||
        r.marque.toLowerCase().contains(recherche) ||
        r.modele.toLowerCase().contains(recherche) ||
        r.problemeSignale.toLowerCase().contains(recherche)
      ).toList();
    }
    
    // Trier par date décroissante
    resultats.sort((a, b) => b.dateDepot.compareTo(a.dateDepot));
    
    setState(() {
      _reparationsFiltrees = resultats;
    });
  }

  void _afficherFiltres() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filtrer par statut',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _statutsDisponibles.map((statut) {
                  bool isSelected = _filtreStatut == statut['value'];
                  return FilterChip(
                    label: Text(statut['label']!),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        _filtreStatut = selected ? statut['value'] : '';
                        _appliquerFiltres();
                      });
                      Navigator.pop(context);
                    },
                    selectedColor: const Color(0xFF3498DB).withOpacity(0.3),
                    checkmarkColor: const Color(0xFF3498DB),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _filtreStatut = '';
                      _searchController.clear();
                      _appliquerFiltres();
                    });
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey[300],
                    foregroundColor: Colors.black87,
                  ),
                  child: const Text('Réinitialiser les filtres'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _afficherDetails(Reparation reparation) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _buildDetailsSheet(reparation),
    );
  }

  Widget _buildDetailsSheet(Reparation reparation) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: ListView(
            controller: scrollController,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              
              Text(
                'Détails de la réparation',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: reparation.getStatutColor().withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: reparation.getStatutColor(),
                    width: 1.5,
                  ),
                ),
                child: Text(
                  reparation.getStatutLabel(),
                  style: TextStyle(
                    color: reparation.getStatutColor(),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              _buildDetailRow('Numéro de ticket', reparation.numeroTicket, Icons.confirmation_number),
              _buildDetailRow('Type d\'appareil', reparation.typeAppareil, Icons.devices),
              _buildDetailRow('Marque', reparation.marque, Icons.business),
              _buildDetailRow('Modèle', reparation.modele, Icons.phone_android),
              const Divider(height: 32),
              
              _buildDetailRow('Problème signalé', reparation.problemeSignale, Icons.error_outline),
              if (reparation.diagnostic.isNotEmpty)
                _buildDetailRow('Diagnostic', reparation.diagnostic, Icons.medical_services),
              const Divider(height: 32),
              
              _buildDetailRow('Date de dépôt', reparation.dateDepot.toFrenchFormat(), Icons.calendar_today),
              if (reparation.dateDebutReparation != null)
                _buildDetailRow('Début réparation', reparation.dateDebutReparation!.toFrenchFormat(), Icons.build),
              if (reparation.dateFinReparation != null)
                _buildDetailRow('Fin réparation', reparation.dateFinReparation!.toFrenchFormat(), Icons.check_circle),
              if (reparation.dateRetrait != null)
                _buildDetailRow('Date de retrait', reparation.dateRetrait!.toFrenchFormat(), Icons.exit_to_app),
              const Divider(height: 32),
              
              _buildDetailRow('Technicien assigné', reparation.nomTechnicien, Icons.person),
              _buildDetailRow('Coût estimé', '${reparation.coutEstime.toStringAsFixed(2)} DT', Icons.attach_money),
              if (reparation.coutFinal > 0)
                _buildDetailRow('Coût final', '${reparation.coutFinal.toStringAsFixed(2)} DT', Icons.payments),
              
              if (reparation.commentaires != null && reparation.commentaires!.isNotEmpty) ...[
                const Divider(height: 32),
                const Text(
                  'Commentaires',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C3E50),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(reparation.commentaires!),
                ),
              ],
              
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3498DB),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Fermer',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: const Color(0xFF3498DB)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
        backgroundColor: const Color(0xFF3498DB),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _afficherFiltres,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _chargerHistorique,
          ),
        ],
      ),
      body: Column(
        children: [
          // Barre de recherche
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher (ticket, appareil, marque...)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _appliquerFiltres();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: Colors.grey[100],
              ),
              onChanged: (value) => _appliquerFiltres(),
            ),
          ),
          
          // Affichage des filtres actifs
          if (_filtreStatut != null && _filtreStatut!.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: Colors.blue[50],
              child: Row(
                children: [
                  const Icon(Icons.filter_alt, size: 16),
                  const SizedBox(width: 8),
                  Text(
                    'Filtre: ${_statutsDisponibles.firstWhere((s) => s['value'] == _filtreStatut)['label']}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _filtreStatut = '';
                        _appliquerFiltres();
                      });
                    },
                    child: const Text('Supprimer'),
                  ),
                ],
              ),
            ),
          
          // Liste des réparations
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                    ? _buildErrorWidget()
                    : _reparationsFiltrees.isEmpty
                        ? _buildEmptyWidget()
                        : RefreshIndicator(
                            onRefresh: _chargerHistorique,
                            child: ListView.builder(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              itemCount: _reparationsFiltrees.length,
                              itemBuilder: (context, index) {
                                return ReparationCard(
                                  reparation: _reparationsFiltrees[index],
                                  onTap: () => _afficherDetails(_reparationsFiltrees[index]),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Erreur de chargement',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Une erreur est survenue',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _chargerHistorique,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3498DB),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.history, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'Aucun historique',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _searchController.text.isNotEmpty || (_filtreStatut != null && _filtreStatut!.isNotEmpty)
                  ? 'Aucun résultat trouvé pour ces critères'
                  : 'Vous n\'avez pas encore d\'historique de réparations',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}