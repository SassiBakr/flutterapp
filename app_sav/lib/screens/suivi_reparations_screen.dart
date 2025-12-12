import 'package:flutter/material.dart';
import '../models/reparation.dart';
import '../services/reparation_service.dart';
import '../widgets/reparation_card.dart';
import '../utils/date_utils.dart';

class SuiviReparationsScreen extends StatefulWidget {
  final int clientId;

  const SuiviReparationsScreen({
    Key? key,
    required this.clientId,
  }) : super(key: key);

  @override
  State<SuiviReparationsScreen> createState() => _SuiviReparationsScreenState();
}

class _SuiviReparationsScreenState extends State<SuiviReparationsScreen> {
  final ReparationService _service = ReparationService();
  List<Reparation> _reparations = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _chargerReparationsEnCours();
  }

  Future<void> _chargerReparationsEnCours() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final reparations = await _service.getReparationsEnCours(widget.clientId);
      setState(() {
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
              // Handle bar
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
              
              // Titre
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
        title: const Text('Suivi des Réparations'),
        backgroundColor: const Color(0xFF3498DB),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _chargerReparationsEnCours,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? _buildErrorWidget()
              : _reparations.isEmpty
                  ? _buildEmptyWidget()
                  : RefreshIndicator(
                      onRefresh: _chargerReparationsEnCours,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        itemCount: _reparations.length,
                        itemBuilder: (context, index) {
                          return ReparationCard(
                            reparation: _reparations[index],
                            onTap: () => _afficherDetails(_reparations[index]),
                          );
                        },
                      ),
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
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Erreur de chargement',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Une erreur est survenue',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _chargerReparationsEnCours,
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
            Icon(
              Icons.check_circle_outline,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            const Text(
              'Aucune réparation en cours',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Vous n\'avez actuellement aucune réparation en cours',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}