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

  factory OutingModel.fromJson(Map<String, dynamic> json) { //factory bech nconvertiw data mta3 api lobjet OutingModel, ken fama chi champ mawjoud fi json w mawjoud fi OutingModel, nconvertiwha, w ken fama champ mawjoud fi json w mawjoudch fi OutingModel, nignorewha, w ken fama champ mawjoudch fi json w mawjoud fi OutingModel, n3tiwh valeur par defaut.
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

// class hedhi fiha les models mta3 outing, ken 7ab tbadl chi haja mta3 lapp, badlha houni w bech ykoun effect 3la kol les fichiers li yesta3mlouha.