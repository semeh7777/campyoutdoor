/// Modèle site de camping de l'application Campy Outdoors.
class SiteModel {
  final int id;
  final String nom;
  final String? description;
  final String? localisation;
  final double? latitude;
  final double? longitude;
  final String? image;
  final String? capacite;
  final String? prix;
  final DateTime? createdAt;

  const SiteModel({
    required this.id,
    required this.nom,
    this.description,
    this.localisation,
    this.latitude,
    this.longitude,
    this.image,
    this.capacite,
    this.prix,
    this.createdAt,
  });

  /// Créer un SiteModel depuis un JSON de l'API
  factory SiteModel.fromJson(Map<String, dynamic> json) {
    return SiteModel(
      id: json['id'] as int,
      nom: json['nom'] as String,
      description: json['description'] as String?,
      localisation: json['localisation'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      image: json['image'] as String?,
      capacite: json['capacite']?.toString(),
      prix: json['prix']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  /// Convertit le modèle en JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'nom': nom,
    if (description != null) 'description': description,
    if (localisation != null) 'localisation': localisation,
    if (latitude != null) 'latitude': latitude,
    if (longitude != null) 'longitude': longitude,
    if (image != null) 'image': image,
    if (capacite != null) 'capacite': capacite,
    if (prix != null) 'prix': prix,
  };

  SiteModel copyWith({
    int? id,
    String? nom,
    String? description,
    String? localisation,
    double? latitude,
    double? longitude,
    String? image,
    String? capacite,
    String? prix,
  }) {
    return SiteModel(
      id: id ?? this.id,
      nom: nom ?? this.nom,
      description: description ?? this.description,
      localisation: localisation ?? this.localisation,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      image: image ?? this.image,
      capacite: capacite ?? this.capacite,
      prix: prix ?? this.prix,
    );
  }

  @override
  String toString() => 'SiteModel(id: $id, nom: $nom)';
}
