import 'dart:convert';

import '../models/stats_models.dart';
import '../../../core/network/api_client.dart';
import 'stats_repository.dart';

/// Implémentation du repository utilisant l'API backend.
///
/// Récupère les statistiques depuis le serveur via l'endpoint `/stats`.
/// L'API doit retourner un JSON avec la structure suivante :
/// ```json
/// {
///   "repairs": [
///     { "monthLabel": "Jan", "count": 42 },
///     ...
///   ],
///   "satisfaction": [
///     { "monthLabel": "Jan", "score": 82 },
///     ...
///   ],
///   "interventionSplit": [
///     { "type": "Écran", "percentage": 38 },
///     ...
///   ]
/// }
/// ```
class ApiStatsRepository implements StatsRepository {
  /// Constructeur avec une instance de [ApiClient].
  ///
  /// L'ApiClient doit être configuré avec l'URL de base du backend
  /// et gérer l'authentification automatiquement.
  ApiStatsRepository(this._apiClient);

  final ApiClient _apiClient;

  static const String _endpoint = '/stats';

  @override
  Future<StatsSnapshot> loadStats() async {
    try {
      final response = await _apiClient.get(_endpoint);

      if (response.statusCode == 200) {
        final json = _parseJsonResponse(response.body);
        return _mapJsonToStatsSnapshot(json);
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
      throw Exception('Erreur lors du chargement des statistiques : $e');
    }
  }

  /// Parse la réponse JSON du serveur.
  Map<String, dynamic> _parseJsonResponse(String body) {
    try {
      if (body.isEmpty) {
        throw Exception('Réponse vide du serveur');
      }
      
      final dynamic parsed = jsonDecode(body);
      return parsed as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Erreur lors du parsing JSON : $e');
    }
  }

  /// Convertit le JSON en [StatsSnapshot].
  StatsSnapshot _mapJsonToStatsSnapshot(Map<String, dynamic> json) {
    try {
      // Parse les réparations mensuelles
      final repairsJson = json['repairs'] as List<dynamic>? ?? [];
      final repairs = repairsJson
          .map((item) => MonthlyRepairs(
                monthLabel: item['monthLabel'] as String? ?? '',
                count: (item['count'] as num?)?.toInt() ?? 0,
              ))
          .toList();

      // Parse la satisfaction client
      final satisfactionJson = json['satisfaction'] as List<dynamic>? ?? [];
      final satisfaction = satisfactionJson
          .map((item) => CustomerSatisfaction(
                monthLabel: item['monthLabel'] as String? ?? '',
                score: (item['score'] as num?)?.toDouble() ?? 0.0,
              ))
          .toList();

      // Parse la répartition des interventions
      final splitJson = json['interventionSplit'] as List<dynamic>? ?? [];
      final interventionSplit = splitJson
          .map((item) => InterventionSplit(
                type: item['type'] as String? ?? '',
                percentage: (item['percentage'] as num?)?.toDouble() ?? 0.0,
              ))
          .toList();

      return StatsSnapshot(
        repairs: repairs,
        satisfaction: satisfaction,
        interventionSplit: interventionSplit,
      );
    } catch (e) {
      throw Exception('Erreur lors du mapping des données : $e');
    }
  }
}

