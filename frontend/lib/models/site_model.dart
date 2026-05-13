import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:pfe_app/config/api_config.dart';

class SiteModel {
  final int id;
  final String nom;
  final String? description;
  final String? localisation;
  final int? capacite;
  final double? prixNuit;
  final double rating;
  final int reviewCount;
  final int reservationsCount;
  final List<String> tags;
  final List<String> images;

  SiteModel({
    required this.id,
    required this.nom,
    this.description,
    this.localisation,
    this.capacite,
    this.prixNuit,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.reservationsCount = 0,
    this.tags = const [],
    this.images = const [],
  });

  IconData get icon {
    final allText = (nom + (description ?? '') + tags.join(' ')).toLowerCase();
    if (allText.contains('plage') || allText.contains('mer')) return Icons.beach_access;
    if (allText.contains('désert') || allText.contains('sahara')) return Icons.wb_sunny;
    if (allText.contains('forêt') || allText.contains('bois')) return Icons.forest;
    if (allText.contains('lac') || allText.contains('eau')) return Icons.water;
    if (allText.contains('nature') || allText.contains('parc')) return Icons.park;
    return Icons.terrain;
  }

  Color get iconColor {
    final allText = (nom + (description ?? '') + tags.join(' ')).toLowerCase();
    if (allText.contains('plage') || allText.contains('mer')) return Colors.blue;
    if (allText.contains('désert') || allText.contains('sahara')) return Colors.orange;
    if (allText.contains('forêt') || allText.contains('bois')) return Colors.green;
    if (allText.contains('lac') || allText.contains('eau')) return Colors.lightBlue;
    if (allText.contains('nature') || allText.contains('parc')) return Colors.teal;
    return Colors.brown;
  }

  String getFirstImageUrl() {
    if (images.isEmpty) return '';
    return ApiConfig.normalizeUrl(images[0]);
  }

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
      capacite: int.tryParse(json['capacite']?.toString() ?? '0'),
      prixNuit: double.tryParse(json['prix_nuit']?.toString() ?? '0.0'),
      rating: double.tryParse((json['avg_rating'] ?? json['rating'])?.toString() ?? '0.0') ?? 0.0,
      reviewCount: int.tryParse(json['review_count']?.toString() ?? '0') ?? 0,
      reservationsCount: int.tryParse(json['reservations_count']?.toString() ?? '0') ?? 0,
      tags: tags,
      images: images,
    );
  }
}



// class hedhi fiha les models mta3 site, ken 7ab tbadl chi haja mta3 lapp, badlha houni w bech ykoun effect 3la kol les fichiers li yesta3mlouha.
