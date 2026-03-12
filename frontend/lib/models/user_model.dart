/// Modèle utilisateur de l'application Campy Outdoors.
class UserModel {
  final int id;
  final String nom;
  final String email;
  final String role;
  final String? avatar;
  final DateTime? createdAt;

  const UserModel({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    this.avatar,
    this.createdAt,
  });

  /// Créer un UserModel depuis un JSON de l'API
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      nom: json['nom'] as String,
      email: json['email'] as String,
      role: json['role'] as String? ?? 'user',
      avatar: json['avatar'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  /// Convertit le modèle en JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'nom': nom,
    'email': email,
    'role': role,
    if (avatar != null) 'avatar': avatar,
    if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
  };

  /// Retourne une copie modifiée
  UserModel copyWith({
    int? id,
    String? nom,
    String? email,
    String? role,
    String? avatar,
    DateTime? createdAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      email: email ?? this.email,
      role: role ?? this.role,
      avatar: avatar ?? this.avatar,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isAdmin => role == 'admin';

  @override
  String toString() =>
      'UserModel(id: $id, nom: $nom, email: $email, role: $role)';
}
