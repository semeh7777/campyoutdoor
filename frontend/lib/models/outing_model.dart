/// Modèle sortie (outing) de l'application Campy Outdoors.
class OutingModel {
  final int id;
  final String titre;
  final String? description;
  final String? lieu;
  final DateTime? dateDebut;
  final DateTime? dateFin;
  final int? nombreMax;
  final int? organisateurId;
  final String? organisateurNom;
  final String? statut;
  final DateTime? createdAt;

  const OutingModel({
    required this.id,
    required this.titre,
    this.description,
    this.lieu,
    this.dateDebut,
    this.dateFin,
    this.nombreMax,
    this.organisateurId,
    this.organisateurNom,
    this.statut,
    this.createdAt,
  });

  /// Créer un OutingModel depuis un JSON de l'API
  factory OutingModel.fromJson(Map<String, dynamic> json) {
    return OutingModel(
      id: json['id'] as int,
      titre: json['titre'] as String,
      description: json['description'] as String?,
      lieu: json['lieu'] as String?,
      dateDebut: json['date_debut'] != null
          ? DateTime.tryParse(json['date_debut'])
          : null,
      dateFin: json['date_fin'] != null
          ? DateTime.tryParse(json['date_fin'])
          : null,
      nombreMax: json['nombre_max'] as int?,
      organisateurId: json['organisateur_id'] as int?,
      organisateurNom: json['organisateur_nom'] as String?,
      statut: json['statut'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
    );
  }

  /// Convertit le modèle en JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'titre': titre,
    if (description != null) 'description': description,
    if (lieu != null) 'lieu': lieu,
    if (dateDebut != null) 'date_debut': dateDebut!.toIso8601String(),
    if (dateFin != null) 'date_fin': dateFin!.toIso8601String(),
    if (nombreMax != null) 'nombre_max': nombreMax,
    if (organisateurId != null) 'organisateur_id': organisateurId,
    if (statut != null) 'statut': statut,
  };

  @override
  String toString() => 'OutingModel(id: $id, titre: $titre)';
}
