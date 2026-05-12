import 'dart:convert';

class SiteModel {
  final int id;
  final String nom;
  final String? description;
  final String? localisation;
  final String? capacite;
  final String? prix;
  final List<String> tags;
  final List<String> images;

  SiteModel({
    required this.id,
    required this.nom,
    this.description,
    this.localisation,
    this.capacite,
    this.prix,
    this.tags = const [],
    this.images = const [],
  });

  factory SiteModel.fromJson(Map<String, dynamic> json) {
    // Parse tags (equipements)
    List<String> tags = [];
    if (json['equipements'] != null) {
      if (json['equipements'] is String) {
        try {
          final decoded = jsonDecode(json['equipements']);
          if (decoded is List) {
            tags = decoded.map((e) => e.toString()).toList();
          }
        } catch (_) {
          tags = [json['equipements'].toString()];
        }
      } else if (json['equipements'] is List) {
        tags = (json['equipements'] as List).map((e) => e.toString()).toList();
      }
    }

    // Parse images
    List<String> images = [];
    if (json['images'] != null) {
      if (json['images'] is String) {
        try {
          final decoded = jsonDecode(json['images']);
          if (decoded is List) {
            images = decoded.map((e) => e.toString()).toList();
          }
        } catch (_) {
          images = json['images']
              .toString()
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();
        }
      } else if (json['images'] is List) {
        images = (json['images'] as List).map((e) => e.toString()).toList();
      }
    }

    return SiteModel(
      id: json['id'] as int? ?? 0,
      nom: json['nom'] as String? ?? '',
      description: json['description'] as String?,
      localisation: json['localisation'] as String?,
      capacite: json['capacite']?.toString(),
      prix: json['prix_nuit']?.toString(),
      tags: tags,
      images: images,
    );
  }
}



// class hedhi fiha les models mta3 site, ken 7ab tbadl chi haja mta3 lapp, badlha houni w bech ykoun effect 3la kol les fichiers li yesta3mlouha.
