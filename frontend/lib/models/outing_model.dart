class OutingModel {
  final int id;
  final String titre;
  final String? lieu;
  final DateTime? dateDebut;
  final DateTime? dateFin;
  final int? nombreMax;
  final String? organisateurNom;
  final String? statut;

  OutingModel({
    required this.id,
    required this.titre,
    this.lieu,
    this.dateDebut,
    this.dateFin,
    this.nombreMax,
    this.organisateurNom,
    this.statut,
  });

  factory OutingModel.fromJson(Map<String, dynamic> json) {
    return OutingModel(
      id: json['id'] as int? ?? 0,
      titre: json['titre'] as String? ?? '',
      lieu: json['lieu'] as String?,
      dateDebut: json['date_debut'] != null ? DateTime.tryParse(json['date_debut']) : null,
      dateFin: json['date_fin'] != null ? DateTime.tryParse(json['date_fin']) : null,
      nombreMax: json['nombre_max'] as int?,
      organisateurNom: json['organisateur_nom'] as String?,
      statut: json['statut'] as String?,
    );
  }
}
