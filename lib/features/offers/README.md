# Gestion des Offres et Promotions

Ce module permet aux administrateurs de gérer les offres et promotions de l'application SAV.

## Architecture

Le module suit une architecture MVVM (Model-View-ViewModel) :

- **Models** : `lib/features/offers/models/offer.dart`
- **ViewModels** : `lib/features/offers/viewmodels/offer_view_model.dart`
- **Views** : `lib/features/offers/presentation/`
- **Repositories** : `lib/features/offers/data/`

## Implémentations disponibles

### 1. InMemoryOfferRepository (par défaut)
Stockage en mémoire, utile pour les tests et le développement.

```dart
final repository = InMemoryOfferRepository();
final viewModel = OfferViewModel(repository);
```

### 2. FirebaseOfferRepository
Stockage dans Firebase Cloud Firestore.

**Prérequis :**
```yaml
dependencies:
  cloud_firestore: ^latest
```

**Utilisation :**
```dart
import 'package:cloud_firestore/cloud_firestore.dart';

final firestore = FirebaseFirestore.instance;
final repository = FirebaseOfferRepository(firestore);
final viewModel = OfferViewModel(repository);
```

### 3. SQLiteOfferRepository
Stockage local avec SQLite.

**Prérequis :**
```yaml
dependencies:
  sqflite: ^latest
  path: ^latest
  path_provider: ^latest
```

**Utilisation :**
```dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

final dbPath = await getDatabasesPath();
final db = await openDatabase(
  join(dbPath, 'sav.db'),
  version: 1,
  onCreate: (db, version) {
    return db.execute('''
      CREATE TABLE offers(
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        discountPercent REAL NOT NULL,
        startDate TEXT NOT NULL,
        endDate TEXT NOT NULL,
        active INTEGER NOT NULL,
        createdAt TEXT,
        updatedAt TEXT
      )
    ''');
  },
);
final repository = SQLiteOfferRepository(db);
final viewModel = OfferViewModel(repository);
```

### 4. ApiOfferRepository
Stockage via l'API backend.

**Utilisation :**
```dart
import 'package:sav/core/network/api_client.dart';

final apiClient = ApiClient(baseUrl: 'https://api.example.com/api/v1');
final repository = ApiOfferRepository(apiClient);
final viewModel = OfferViewModel(repository);
```

## Protection d'accès

L'accès à la page d'administration est protégé par le widget `AdminGuard` :

```dart
AdminGuard(
  child: OfferAdminPage(),
)
```

Seuls les utilisateurs avec le rôle `admin`, `administrator` ou `super_admin` peuvent accéder.

## Fonctionnalités

- ✅ Créer une nouvelle promotion
- ✅ Modifier une promotion existante
- ✅ Supprimer une promotion
- ✅ Activer/désactiver une promotion
- ✅ Voir les promotions actives, programmées, inactives et expirées
- ✅ Affichage des dates de validité
- ✅ Interface Material 3 moderne

