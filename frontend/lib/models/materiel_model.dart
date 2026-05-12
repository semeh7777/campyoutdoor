import 'dart:convert'; //bech nesta3mil jsonDecode fiha bech nconvertiw response mta3 api

class Materiel {
  final int id;
  final String nom;
  final String description;
  final double prixLocation;
  final int disponibilite;
  final List<String> images;
  final int guideId;
  final String? guideNom;

  Materiel({
    required this.id,
    required this.nom,
    required this.description,
    required this.prixLocation,
    required this.disponibilite,
    required this.images,
    required this.guideId,
    this.guideNom,
  });

  factory Materiel.fromJson(Map<String, dynamic> json) {
    List<String> images = [];
    final rawImages = json['images'] ?? json['image_url'];
    if (rawImages != null) {
      if (rawImages is String && rawImages.isNotEmpty) {
        if (rawImages.startsWith('[') && rawImages.endsWith(']')) {
          try {
            images = (jsonDecode(rawImages) as List).map((e) => e.toString()).toList();
          } catch (_) {
            images = [rawImages];
          }
        } else {
          images = rawImages.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        }
      } else if (rawImages is List) {
        images = rawImages.map((e) => e.toString()).toList();
      }
    }

    return Materiel(
      id: json['id'],
      nom: json['nom'],
      description: json['description'] ?? '',
      prixLocation: double.parse(json['prix_location'].toString()),
      disponibilite: json['disponibilite'],
      images: images,
      guideId: json['guide_id'],
      guideNom: json['guide_nom'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'description': description,
      'prix_location': prixLocation,
      'disponibilite': disponibilite,
      'images': jsonEncode(images),
      'guide_id': guideId,
    };
  }

  String get firstImage => images.isNotEmpty ? images[0] : '';
}

class LocationMateriel {
  final int id;
  final int userId;
  final int materielId;
  final DateTime dateDebut;
  final DateTime dateFin;
  final int quantite;
  final double prixTotal;
  final String status;
  final String? materielNom;
  final String? materielImageUrl;
  final String? clientNom;
  final String? clientTel;
  final String? guideNom;

  LocationMateriel({
    required this.id,
    required this.userId,
    required this.materielId,
    required this.dateDebut,
    required this.dateFin,
    required this.quantite,
    required this.prixTotal,
    required this.status,
    this.materielNom,
    this.materielImageUrl,
    this.clientNom,
    this.clientTel,
    this.guideNom,
  });

  factory LocationMateriel.fromJson(Map<String, dynamic> json) {
    return LocationMateriel(
      id: json['id'],
      userId: json['user_id'],
      materielId: json['materiel_id'],
      dateDebut: DateTime.parse(json['date_debut']),
      dateFin: DateTime.parse(json['date_fin']),
      quantite: json['quantite'],
      prixTotal: double.parse(json['prix_total'].toString()),
      status: json['status'],
      materielNom: json['nom'],
      materielImageUrl: json['image_url'],
      clientNom: json['client_nom'],
      clientTel: json['client_tel'],
      guideNom: json['guide_nom'],
    );
  }
}




// class hedhi fiha les models mta3 materiel w location materiel, ken 7ab tbadl chi haja mta3 lapp, badlha houni w bech ykoun effect 3la kol les fichiers li yesta3mlouha.