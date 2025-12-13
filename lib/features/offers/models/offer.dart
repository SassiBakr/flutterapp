/// Modèle représentant une offre/promotion dans l'application SAV.
///
/// Une offre contient :
/// - Un titre et une description
/// - Un pourcentage de réduction
/// - Des dates de début et de fin de validité
/// - Un statut actif/inactif
class Offer {
  final String id;
  final String title;
  final String description;
  final double discountPercent;
  final DateTime startDate;
  final DateTime endDate;
  final bool active;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Offer({
    required this.id,
    required this.title,
    required this.description,
    required this.discountPercent,
    required this.startDate,
    required this.endDate,
    required this.active,
    this.createdAt,
    this.updatedAt,
  });

  /// Crée une copie de l'offre avec des valeurs modifiées.
  Offer copyWith({
    String? id,
    String? title,
    String? description,
    double? discountPercent,
    DateTime? startDate,
    DateTime? endDate,
    bool? active,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Offer(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      discountPercent: discountPercent ?? this.discountPercent,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Vérifie si l'offre est expirée (date de fin dépassée).
  bool get isExpired => DateTime.now().isAfter(endDate);

  /// Vérifie si l'offre est actuellement active (active ET non expirée).
  bool get isCurrentlyActive => active && !isExpired && DateTime.now().isAfter(startDate);

  /// Vérifie si l'offre est programmée pour le futur.
  bool get isScheduled => DateTime.now().isBefore(startDate);

  /// Convertit l'offre en Map pour la sérialisation (Firebase/SQLite).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'discountPercent': discountPercent,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'active': active,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Crée une offre à partir d'un Map (désérialisation).
  factory Offer.fromJson(Map<String, dynamic> json) {
    return Offer(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      discountPercent: (json['discountPercent'] as num).toDouble(),
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      active: json['active'] as bool? ?? true,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }
}

