import 'dart:convert';

import '../models/offer.dart';
import '../../../core/network/api_client.dart';
import 'offer_repository.dart';

/// Implémentation du repository utilisant l'API backend.
///
/// Récupère et modifie les offres depuis le serveur via l'endpoint `/offers`.
/// L'API doit supporter les opérations CRUD standard.
class ApiOfferRepository implements OfferRepository {
  /// Constructeur avec une instance de [ApiClient].
  ///
  /// L'ApiClient doit être configuré avec l'URL de base du backend
  /// et gérer l'authentification automatiquement.
  ApiOfferRepository(this._apiClient);

  final ApiClient _apiClient;

  static const String _endpoint = '/offers';

  @override
  Future<List<Offer>> fetchOffers() async {
    try {
      final response = await _apiClient.get(_endpoint);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        final offersJson = json['offers'] as List<dynamic>? ?? json['data'] as List<dynamic>? ?? [];
        
        return offersJson
            .map((item) => Offer.fromJson(item as Map<String, dynamic>))
            .toList();
      } else if (response.statusCode == 401) {
        throw Exception('Non autorisé. Veuillez vous reconnecter.');
      } else if (response.statusCode == 403) {
        throw Exception('Accès refusé. Réservé aux administrateurs.');
      } else {
        throw Exception(
          'Erreur serveur (${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Erreur lors du chargement des offres : $e');
    }
  }

  @override
  Future<void> upsertOffer(Offer offer) async {
    try {
      final now = DateTime.now();
      final offerData = offer.toJson();
      
      // Ajoute les timestamps si nécessaire
      if (offer.createdAt == null) {
        offerData['createdAt'] = now.toIso8601String();
      }
      offerData['updatedAt'] = now.toIso8601String();

      // Supprime l'id pour la création, garde-le pour la mise à jour
      final isUpdate = offer.id.isNotEmpty;
      final data = Map<String, dynamic>.from(offerData);
      
      final response = isUpdate
          ? await _apiClient.patch('$_endpoint/${offer.id}', body: data)
          : await _apiClient.post(_endpoint, body: data);

      if (response.statusCode != 200 && response.statusCode != 201) {
        if (response.statusCode == 401) {
          throw Exception('Non autorisé. Veuillez vous reconnecter.');
        } else if (response.statusCode == 403) {
          throw Exception('Accès refusé. Réservé aux administrateurs.');
        } else {
          throw Exception(
            'Erreur serveur (${response.statusCode}): ${response.body}',
          );
        }
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Erreur lors de la sauvegarde de l\'offre : $e');
    }
  }

  @override
  Future<void> deleteOffer(String id) async {
    try {
      final response = await _apiClient.get('$_endpoint/$id/delete');
      // Note: Si votre API utilise DELETE, vous devrez ajouter une méthode delete à ApiClient
      // Pour l'instant, on utilise GET avec un endpoint spécifique

      if (response.statusCode != 200 && response.statusCode != 204) {
        if (response.statusCode == 401) {
          throw Exception('Non autorisé. Veuillez vous reconnecter.');
        } else if (response.statusCode == 403) {
          throw Exception('Accès refusé. Réservé aux administrateurs.');
        } else if (response.statusCode == 404) {
          throw Exception('Offre introuvable.');
        } else {
          throw Exception(
            'Erreur serveur (${response.statusCode}): ${response.body}',
          );
        }
      }
    } catch (e) {
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Erreur lors de la suppression de l\'offre : $e');
    }
  }
}

