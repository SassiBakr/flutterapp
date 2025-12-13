// ==================== data/models/user_model.dart ====================
class UserModel {
  final int? id;
  final String nom;
  final String prenom;
  final String email;
  final String? telephone;
  final String? adresse;
  final String? photoUrl;
  final String typeUser;
  final DateTime? createdAt;
  
  UserModel({
    this.id,
    required this.nom,
    required this.prenom,
    required this.email,
    this.telephone,
    this.adresse,
    this.photoUrl,
    this.typeUser = 'client',
    this.createdAt,
  });
  
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
      email: json['email'] ?? '',
      telephone: json['telephone'],
      adresse: json['adresse'],
      photoUrl: json['photo_url'],
      typeUser: json['type_user'] ?? 'client',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
      'telephone': telephone,
      'adresse': adresse,
      'photo_url': photoUrl,
      'type_user': typeUser,
      'created_at': createdAt?.toIso8601String(),
    };
  }
  
  String get fullName => '$prenom $nom';
  
  UserModel copyWith({
    int? id,
    String? nom,
    String? prenom,
    String? email,
    String? telephone,
    String? adresse,
    String? photoUrl,
    String? typeUser,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      prenom: prenom ?? this.prenom,
      email: email ?? this.email,
      telephone: telephone ?? this.telephone,
      adresse: adresse ?? this.adresse,
      photoUrl: photoUrl ?? this.photoUrl,
      typeUser: typeUser ?? this.typeUser,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}