import 'package:flutter/material.dart';
import '../models/rendez_vous.dart';
import '../services/rendez_vous_service.dart';
import '../widgets/rendez_vous_card.dart';

class PlanningRendezVousScreen extends StatefulWidget {
  final int technicienId;
  final String nomTechnicien;

  const PlanningRendezVousScreen({
    Key? key,
    required this.technicienId,
    required this.nomTechnicien,
  }) : super(key: key);

  @override
  State<PlanningRendezVousScreen> createState() => _PlanningRendezVousScreenState();
}

class _PlanningRendezVousScreenState extends State<PlanningRendezVousScreen> {
  final RendezVousService _rdvService = RendezVousService();
  List<RendezVous> _rendezVous = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _selectedView = 'liste'; // 'liste', 'jour', 'semaine', 'mois'
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _chargerRendezVous();
  }

  Future<void> _chargerRendezVous() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final rdv = await _rdvService.getRendezVousByTechnicien(widget.technicienId);
      setState(() {
        _rendezVous = rdv;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  List<RendezVous> get _rendezVousFiltres {
    switch (_selectedView) {
      case 'jour':
        return _rendezVous.where((rdv) =>
            rdv.dateHeure.year == _selectedDate.year &&
            rdv.dateHeure.month == _selectedDate.month &&
            rdv.dateHeure.day == _selectedDate.day).toList();
      case 'semaine':
        final startOfWeek = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return _rendezVous.where((rdv) =>
            rdv.dateHeure.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
            rdv.dateHeure.isBefore(endOfWeek.add(const Duration(days: 1)))).toList();
      case 'mois':
        return _rendezVous.where((rdv) =>
            rdv.dateHeure.year == _selectedDate.year &&
            rdv.dateHeure.month == _selectedDate.month).toList();
      default:
        return _rendezVous;
    }
  }

  List<RendezVous> get _rendezVousAujourdhui {
    final today = DateTime.now();
    return _rendezVous.where((rdv) =>
        rdv.dateHeure.year == today.year &&
        rdv.dateHeure.month == today.month &&
        rdv.dateHeure.day == today.day).toList();
  }

  void _changerDate(int delta) {
    setState(() {
      switch (_selectedView) {
        case 'jour':
          _selectedDate = _selectedDate.add(Duration(days: delta));
          break;
        case 'semaine':
          _selectedDate = _selectedDate.add(Duration(days: delta * 7));
          break;
        case 'mois':
          _selectedDate = DateTime(
            _selectedDate.year,
            _selectedDate.month + delta,
            _selectedDate.day,
          );
          break;
      }
    });
  }

  String _getTitrePeriode() {
    switch (_selectedView) {
      case 'jour':
        return '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}';
      case 'semaine':
        final startOfWeek = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        return '${startOfWeek.day.toString().padLeft(2, '0')}/${startOfWeek.month.toString().padLeft(2, '0')} - ${endOfWeek.day.toString().padLeft(2, '0')}/${endOfWeek.month.toString().padLeft(2, '0')}/${endOfWeek.year}';
      case 'mois':
        final mois = [
          'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
          'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
        ];
        return '${mois[_selectedDate.month - 1]} ${_selectedDate.year}';
      default:
        return 'Tous les rendez-vous';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Planning Rendez-vous'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _chargerRendezVous,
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
                        onPressed: _chargerRendezVous,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    // Résumé du jour
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.blue.shade50,
                      child: Row(
                        children: [
                          const Icon(Icons.today, color: Colors.blue),
                          const SizedBox(width: 8),
                          Text(
                            'Aujourd\'hui : ${_rendezVousAujourdhui.length} rendez-vous',
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Sélecteur de vue
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.grey[100],
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Text(
                                'Vue :',
                                style: TextStyle(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      FilterChip(
                                        label: const Text('Liste'),
                                        selected: _selectedView == 'liste',
                                        onSelected: (selected) {
                                          setState(() {
                                            _selectedView = 'liste';
                                          });
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      FilterChip(
                                        label: const Text('Jour'),
                                        selected: _selectedView == 'jour',
                                        onSelected: (selected) {
                                          setState(() {
                                            _selectedView = 'jour';
                                          });
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      FilterChip(
                                        label: const Text('Semaine'),
                                        selected: _selectedView == 'semaine',
                                        onSelected: (selected) {
                                          setState(() {
                                            _selectedView = 'semaine';
                                          });
                                        },
                                      ),
                                      const SizedBox(width: 8),
                                      FilterChip(
                                        label: const Text('Mois'),
                                        selected: _selectedView == 'mois',
                                        onSelected: (selected) {
                                          setState(() {
                                            _selectedView = 'mois';
                                          });
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (_selectedView != 'liste') ...[
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.chevron_left),
                                  onPressed: () => _changerDate(-1),
                                ),
                                Expanded(
                                  child: Text(
                                    _getTitrePeriode(),
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.chevron_right),
                                  onPressed: () => _changerDate(1),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Liste des rendez-vous
                    Expanded(
                      child: _rendezVousFiltres.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.calendar_today,
                                    size: 64,
                                    color: Colors.grey[400],
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Aucun rendez-vous',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 18,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _selectedView == 'liste'
                                        ? 'Vous n\'avez aucun rendez-vous planifié'
                                        : 'Aucun rendez-vous pour cette période',
                                    style: TextStyle(
                                      color: Colors.grey[500],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _rendezVousFiltres.length,
                              itemBuilder: (context, index) {
                                final rdv = _rendezVousFiltres[index];
                                return GestureDetector(
                                  onTap: () {
                                    // Navigation vers détail du rendez-vous
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => DetailRendezVousScreen(
                                          rendezVous: rdv,
                                          onRendezVousModifie: _chargerRendezVous,
                                        ),
                                      ),
                                    );
                                  },
                                  child: RendezVousCard(
                                    rendezVous: rdv,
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

// Écran de détail de rendez-vous (à créer séparément)
class DetailRendezVousScreen extends StatelessWidget {
  final RendezVous rendezVous;
  final VoidCallback onRendezVousModifie;

  const DetailRendezVousScreen({
    Key? key,
    required this.rendezVous,
    required this.onRendezVousModifie,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail Rendez-vous'),
      ),
      body: const Center(
        child: Text('Écran de détail de rendez-vous à implémenter'),
      ),
    );
  }
}