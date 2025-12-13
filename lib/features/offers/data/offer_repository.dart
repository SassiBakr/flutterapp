import 'dart:async';

import '../models/offer.dart';

abstract class OfferRepository {
  Future<List<Offer>> fetchOffers();
  Future<void> upsertOffer(Offer offer);
  Future<void> deleteOffer(String id);
}

/// Implémentation de référence en mémoire.
///
/// Remplacez par une version Firebase (Cloud Firestore) ou SQLite
/// en conservant la même interface pour ne pas impacter les vues.
///
/// Voir :
/// - [FirebaseOfferRepository] pour une implémentation Firebase
/// - [SQLiteOfferRepository] pour une implémentation SQLite
class InMemoryOfferRepository implements OfferRepository {
  final List<Offer> _store = [
    Offer(
      id: '1',
      title: 'Réduction batterie',
      description: '15% sur le changement de batterie jusqu\'au 15/02.',
      discountPercent: 15,
      startDate: DateTime.now().subtract(const Duration(days: 5)),
      endDate: DateTime.now().add(const Duration(days: 20)),
      active: true,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Offer(
      id: '2',
      title: 'Diagnostic offert',
      description: 'Diagnostic gratuit pour tout dépôt en boutique.',
      discountPercent: 100,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 10)),
      active: false,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
  ];

  @override
  Future<List<Offer>> fetchOffers() async {
    // Simule un délai réseau
    await Future<void>.delayed(const Duration(milliseconds: 200));
    // Retourne une copie non modifiable, triée par date de création (plus récentes en premier)
    final sorted = List<Offer>.from(_store);
    sorted.sort((a, b) {
      final aDate = a.createdAt ?? a.startDate;
      final bDate = b.createdAt ?? b.startDate;
      return bDate.compareTo(aDate);
    });
    return List<Offer>.unmodifiable(sorted);
  }

  @override
  Future<void> upsertOffer(Offer offer) async {
    final now = DateTime.now();
    final index = _store.indexWhere((o) => o.id == offer.id);
    
    if (index == -1) {
      // Nouvelle offre : ajoute avec createdAt
      _store.add(offer.copyWith(
        createdAt: offer.createdAt ?? now,
        updatedAt: now,
      ));
    } else {
      // Mise à jour : conserve createdAt, met à jour updatedAt
      final existing = _store[index];
      _store[index] = offer.copyWith(
        createdAt: existing.createdAt ?? now,
        updatedAt: now,
      );
    }
  }

  @override
  Future<void> deleteOffer(String id) async {
    _store.removeWhere((offer) => offer.id == id);
  }
}

