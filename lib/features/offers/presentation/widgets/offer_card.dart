import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/offer.dart';

/// Widget Material 3 pour afficher une carte d'offre/promotion.
///
/// Affiche les informations principales de l'offre avec :
/// - Titre et pourcentage de réduction
/// - Description
/// - Dates de validité
/// - Statut (active, inactive, expirée, programmée)
/// - Actions (modifier, supprimer, activer/désactiver)
class OfferCard extends StatelessWidget {
  const OfferCard({
    super.key,
    required this.offer,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final Offer offer;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat.yMMMd('fr_FR');
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    // Détermine le statut et la couleur associée
    final statusInfo = _getStatusInfo(offer, colorScheme);

    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête avec titre et badge de réduction
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.title,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (offer.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          offer.description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '-${offer.discountPercent.toStringAsFixed(0)}%',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Dates de validité
            Row(
              children: [
                Icon(
                  Icons.calendar_month,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${formatter.format(offer.startDate)} - ${formatter.format(offer.endDate)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Badge de statut et actions
            Row(
              children: [
                // Badge de statut
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusInfo.color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: statusInfo.color.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        statusInfo.icon,
                        size: 16,
                        color: statusInfo.color,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        statusInfo.label,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: statusInfo.color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                
                // Switch pour activer/désactiver
                if (!offer.isExpired)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        offer.active ? 'Activée' : 'Désactivée',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(width: 8),
                      Switch(
                        value: offer.active,
                        onChanged: onToggle,
                      ),
                    ],
                  ),
                
                // Boutons d'action
                IconButton(
                  tooltip: 'Modifier',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  style: IconButton.styleFrom(
                    foregroundColor: colorScheme.primary,
                  ),
                ),
                IconButton(
                  tooltip: 'Supprimer',
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                  style: IconButton.styleFrom(
                    foregroundColor: colorScheme.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Retourne les informations de statut (couleur, icône, label).
  _StatusInfo _getStatusInfo(Offer offer, ColorScheme colorScheme) {
    if (offer.isExpired) {
      return _StatusInfo(
        label: 'Expirée',
        color: colorScheme.error,
        icon: Icons.event_busy,
      );
    } else if (offer.isCurrentlyActive) {
      return _StatusInfo(
        label: 'Active',
        color: Colors.green,
        icon: Icons.check_circle,
      );
    } else if (offer.isScheduled) {
      return _StatusInfo(
        label: 'Programmée',
        color: Colors.blue,
        icon: Icons.schedule,
      );
    } else {
      return _StatusInfo(
        label: 'Inactive',
        color: Colors.grey,
        icon: Icons.pause_circle_outline,
      );
    }
  }
}

/// Classe interne pour stocker les informations de statut.
class _StatusInfo {
  const _StatusInfo({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;
}

