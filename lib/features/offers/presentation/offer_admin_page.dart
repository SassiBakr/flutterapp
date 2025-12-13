import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/widgets/admin_guard.dart';
import '../viewmodels/offer_view_model.dart';
import 'offer_form_sheet.dart';
import 'widgets/offer_card.dart';

/// Page d'administration des offres et promotions.
///
/// Permet aux administrateurs de :
/// - Créer, modifier et supprimer des offres
/// - Activer/désactiver des promotions
/// - Voir les promotions en cours avec leurs dates de validité
///
/// L'accès est protégé par [AdminGuard] pour les administrateurs uniquement.
class OfferAdminPage extends StatelessWidget {
  const OfferAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminGuard(
      child: Scaffold(
        body: Consumer<OfferViewModel>(
          builder: (context, vm, _) {
            // Séparation des offres par statut
            final activeOffers = vm.offers.where((o) => o.isCurrentlyActive).toList();
            final scheduledOffers = vm.offers.where((o) => o.isScheduled).toList();
            final inactiveOffers = vm.offers
                .where((o) => !o.isCurrentlyActive && !o.isScheduled && !o.isExpired)
                .toList();
            final expiredOffers = vm.offers.where((o) => o.isExpired).toList();

            return RefreshIndicator(
              onRefresh: vm.loadOffers,
              child: CustomScrollView(
                slivers: [
                  // En-tête avec statistiques
                  SliverToBoxAdapter(
                    child: _buildHeader(context, vm),
                  ),
                  
                  // Indicateur de chargement
                  if (vm.isLoading)
                    const SliverToBoxAdapter(
                      child: LinearProgressIndicator(),
                    ),

                  // Message d'erreur
                  if (vm.error != null)
                    SliverToBoxAdapter(
                      child: _buildErrorCard(context, vm.error!),
                    ),

                  // Offres actives
                  if (activeOffers.isNotEmpty)
                    _buildSection(
                      context,
                      title: 'Promotions actives',
                      icon: Icons.local_fire_department,
                      color: Colors.green,
                      offers: activeOffers,
                      vm: vm,
                    ),

                  // Offres programmées
                  if (scheduledOffers.isNotEmpty)
                    _buildSection(
                      context,
                      title: 'Promotions programmées',
                      icon: Icons.schedule,
                      color: Colors.blue,
                      offers: scheduledOffers,
                      vm: vm,
                    ),

                  // Offres inactives
                  if (inactiveOffers.isNotEmpty)
                    _buildSection(
                      context,
                      title: 'Promotions inactives',
                      icon: Icons.pause_circle_outline,
                      color: Colors.grey,
                      offers: inactiveOffers,
                      vm: vm,
                    ),

                  // Offres expirées
                  if (expiredOffers.isNotEmpty)
                    _buildSection(
                      context,
                      title: 'Promotions expirées',
                      icon: Icons.event_busy,
                      color: Colors.red,
                      offers: expiredOffers,
                      vm: vm,
                    ),

                  // Message si aucune offre
                  if (vm.offers.isEmpty && !vm.isLoading)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(context),
                    ),
                ],
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton.extended(
          icon: const Icon(Icons.add),
          label: const Text('Nouvelle promotion'),
          onPressed: () => _openForm(context, context.read<OfferViewModel>(), null),
        ),
      ),
    );
  }

  Future<void> _openForm(
    BuildContext context,
    OfferViewModel vm,
    Offer? offer,
  ) async {
    final result = await showModalBottomSheet<Offer>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => OfferFormSheet(offer: offer),
    );

    if (result != null) {
      await vm.saveOffer(result);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              offer == null
                  ? 'Promotion créée'
                  : 'Promotion mise à jour (${DateFormat.yMd().format(result.endDate)})',
            ),
          ),
        );
      }
    }
  }

  /// Construit l'en-tête avec les statistiques des promotions.
  Widget _buildHeader(BuildContext context, OfferViewModel vm) {
    final activeCount = vm.offers.where((o) => o.isCurrentlyActive).length;
    final totalCount = vm.offers.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Gestion des promotions',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _StatChip(
                label: 'Total',
                value: totalCount.toString(),
                icon: Icons.local_offer,
              ),
              const SizedBox(width: 12),
              _StatChip(
                label: 'Actives',
                value: activeCount.toString(),
                icon: Icons.check_circle,
                color: Colors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Construit une carte d'erreur Material 3.
  Widget _buildErrorCard(BuildContext context, String error) {
    return Card(
      color: Theme.of(context).colorScheme.errorContainer,
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                error,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onErrorContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Construit une section de promotions avec un titre et une icône.
  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required List<Offer> offers,
    required OfferViewModel vm,
  }) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(offers.length.toString()),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final offer = offers[index];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: OfferCard(
                  offer: offer,
                  onToggle: (isActive) => vm.toggleOffer(offer.id, isActive),
                  onEdit: () => _openForm(context, vm, offer),
                  onDelete: () => _confirmDelete(context, vm, offer),
                ),
              );
            },
            childCount: offers.length,
          ),
        ),
      ],
    );
  }

  /// Construit l'état vide quand il n'y a aucune promotion.
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.local_offer_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune promotion',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Créez votre première promotion en appuyant sur le bouton ci-dessous',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Demande confirmation avant de supprimer une offre.
  Future<void> _confirmDelete(
    BuildContext context,
    OfferViewModel vm,
    Offer offer,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la promotion ?'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${offer.title}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await vm.deleteOffer(offer.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Promotion "${offer.title}" supprimée'),
            action: SnackBarAction(
              label: 'Annuler',
              onPressed: () {
                // TODO: Implémenter la restauration si nécessaire
              },
            ),
          ),
        );
      }
    }
  }
}

/// Widget pour afficher une statistique avec icône.
class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.label,
    required this.value,
    required this.icon,
    this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 6),
          Text(
            '$value $label',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}

