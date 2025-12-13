import 'dart:async';

import '../models/offer.dart';
import 'offer_repository.dart';

/// Implémentation du repository utilisant SQLite.
///
/// Prérequis :
/// - Ajouter `sqflite: ^latest` et `path: ^latest` dans pubspec.yaml
/// - Ajouter `path_provider: ^latest` pour obtenir le répertoire de l'application
///
/// Exemple d'utilisation :
/// ```dart
/// final dbPath = await getDatabasesPath();
/// final db = await openDatabase('$dbPath/sav.db');
/// final repository = SQLiteOfferRepository(db);
/// ```
class SQLiteOfferRepository implements OfferRepository {
  /// Constructeur avec une instance de Database SQLite.
  ///
  /// Pour utiliser cette implémentation, vous devez d'abord ajouter
  /// les dépendances dans pubspec.yaml :
  /// ```yaml
  /// dependencies:
  ///   sqflite: ^latest
  ///   path: ^latest
  ///   path_provider: ^latest
  /// ```
  ///
  /// Puis initialiser la base de données :
  /// ```dart
  /// final dbPath = await getDatabasesPath();
  /// final db = await openDatabase(
  ///   '$dbPath/sav.db',
  ///   version: 1,
  ///   onCreate: (db, version) {
  ///     return db.execute('''
  ///       CREATE TABLE offers(
  ///         id TEXT PRIMARY KEY,
  ///         title TEXT NOT NULL,
  ///         description TEXT,
  ///         discountPercent REAL NOT NULL,
  ///         startDate TEXT NOT NULL,
  ///         endDate TEXT NOT NULL,
  ///         active INTEGER NOT NULL,
  ///         createdAt TEXT,
  ///         updatedAt TEXT
  ///       )
  ///     ''');
  ///   },
  /// );
  /// ```
  SQLiteOfferRepository(this._db);

  // Note: Ce type est commenté car sqflite n'est pas encore dans pubspec.yaml
  // Décommentez et ajoutez l'import lorsque vous ajouterez la dépendance
  // final Database _db;
  final dynamic _db; // Remplacer par Database quand disponible

  static const String _tableName = 'offers';

  @override
  Future<List<Offer>> fetchOffers() async {
    try {
      // Récupère toutes les offres triées par date de création (plus récentes en premier)
      final List<Map<String, dynamic>> maps = await _db.query(
        _tableName,
        orderBy: 'createdAt DESC',
      );

      return maps.map((map) => Offer.fromJson(map)).toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des offres : $e');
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

      // Convertit les booléens en entiers pour SQLite
      offerData['active'] = offer.active ? 1 : 0;

      // Utilise INSERT OR REPLACE pour créer ou mettre à jour
      await _db.insert(
        _tableName,
        offerData,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw Exception('Erreur lors de la sauvegarde de l\'offre : $e');
    }
  }

  @override
  Future<void> deleteOffer(String id) async {
    try {
      await _db.delete(
        _tableName,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw Exception('Erreur lors de la suppression de l\'offre : $e');
    }
  }
}

