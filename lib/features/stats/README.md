# Dashboard Statistiques SAV

Ce module permet aux administrateurs de consulter les statistiques de l'application SAV.

## Architecture

Le module suit une architecture MVVM (Model-View-ViewModel) :

- **Models** : `lib/features/stats/models/stats_models.dart`
- **ViewModels** : `lib/features/stats/viewmodels/stats_view_model.dart`
- **Views** : `lib/features/stats/presentation/stats_dashboard_page.dart`
- **Repositories** : `lib/features/stats/data/`

## Graphiques disponibles

1. **Graphique en barres** : Nombre de réparations par mois
2. **Graphique en lignes** : Taux de satisfaction client (%)
3. **Graphique en camembert** : Répartition des types d'interventions

## Implémentations disponibles

### 1. FakeStatsRepository (par défaut)
Données statiques pour les tests et le développement.

```dart
final repository = FakeStatsRepository();
final viewModel = StatsViewModel(repository);
```

### 2. ApiStatsRepository
Récupération des données depuis l'API backend.

**Utilisation :**
```dart
import 'package:sav/core/network/api_client.dart';

final apiClient = ApiClient(baseUrl: 'https://api.example.com/api/v1');
final repository = ApiStatsRepository(apiClient);
final viewModel = StatsViewModel(repository);
```

**Format de réponse attendu :**
```json
{
  "repairs": [
    { "monthLabel": "Jan", "count": 42 },
    { "monthLabel": "Fév", "count": 53 }
  ],
  "satisfaction": [
    { "monthLabel": "Jan", "score": 82 },
    { "monthLabel": "Fév", "score": 84 }
  ],
  "interventionSplit": [
    { "type": "Écran", "percentage": 38 },
    { "type": "Batterie", "percentage": 26 }
  ]
}
```

## Protection d'accès

L'accès au dashboard est protégé par le widget `AdminGuard` :

```dart
AdminGuard(
  child: StatsDashboardPage(),
)
```

Seuls les utilisateurs avec le rôle `admin`, `administrator` ou `super_admin` peuvent accéder.

## Packages utilisés

- `fl_chart: ^0.69.0` : Pour les graphiques (barres, lignes, camembert)

## Fonctionnalités

- ✅ Graphique en barres pour les réparations mensuelles
- ✅ Graphique en lignes pour la satisfaction client
- ✅ Graphique en camembert pour la répartition des interventions
- ✅ Actualisation manuelle des données
- ✅ Interface Material 3 moderne
- ✅ Affichage des statistiques globales dans l'en-tête

