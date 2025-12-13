import 'dart:async';

import '../models/offer.dart';
import 'offer_repository.dart';

/// Implémentation du repository utilisant Firebase Cloud Firestore.
///
/// Prérequis :
/// - Ajouter `cloud_firestore: ^latest` dans pubspec.yaml
/// - Initialiser Firebase dans votre application
///
/// Exemple d'utilisation :
/// ```dart
/// final firestore = FirebaseFirestore.instance;
/// final repository = FirebaseOfferRepository(firestore);
/// ```
class FirebaseOfferRepository implements OfferRepository {
  /// Constructeur avec une instance de FirebaseFirestore.
  ///
  /// Pour utiliser cette implémentation, vous devez d'abord ajouter
  /// la dépendance cloud_firestore dans pubspec.yaml :
  /// ```yaml
  /// dependencies:
  ///   cloud_firestore: ^latest
  /// ```
  ///
  /// Puis initialiser Firebase dans votre main.dart :
  /// ```dart
  /// await Firebase.initializeApp();
  /// ```
  FirebaseOfferRepository(this._firestore);

  // Note: Ce type est commenté car cloud_firestore n'est pas encore dans pubspec.yaml
  // Décommentez et ajoutez l'import lorsque vous ajouterez la dépendance
  // final FirebaseFirestore _firestore;
  final dynamic _firestore; // Remplacer par FirebaseFirestore quand disponible

  static const String _collectionName = 'offers';

  @override
  Future<List<Offer>> fetchOffers() async {
    try {
      // Récupère tous les documents de la collection 'offers'
      final snapshot = await _firestore.collection(_collectionName).get();
      
      return snapshot.docs
          .map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return Offer.fromJson({
              ...data,
              'id': doc.id,
            });
          })
          .toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des offres : $e');
    }
  }

  @override
  Future<void> upsertOffer(Offer offer) async {
    try {
      final now = DateTime.now();
      final offerData = offer.toJson();
      
      // Ajoute les timestamps si c'est une nouvelle offre
      if (offer.createdAt == null) {
        offerData['createdAt'] = now.toIso8601String();
      }
      offerData['updatedAt'] = now.toIso8601String();

      // Supprime l'id du JSON car Firestore le gère automatiquement
      final data = Map<String, dynamic>.from(offerData);
      data.remove('id');

      if (offer.id.isEmpty || !await _offerExists(offer.id)) {
        // Création d'une nouvelle offre
        await _firestore.collection(_collectionName).add(data);
      } else {
        // Mise à jour d'une offre existante
        await _firestore
            .collection(_collectionName)
            .doc(offer.id)
            .update(data);
      }
    } catch (e) {
      throw Exception('Erreur lors de la sauvegarde de l\'offre : $e');
    }
  }

  @override
  Future<void> deleteOffer(String id) async {
    try {
      await _firestore.collection(_collectionName).doc(id).delete();
    } catch (e) {
      throw Exception('Erreur lors de la suppression de l\'offre : $e');
    }
  }

  /// Vérifie si une offre existe dans Firestore.
  Future<bool> _offerExists(String id) async {
    final doc = await _firestore.collection(_collectionName).doc(id).get();
    return doc.exists;
  }
}

