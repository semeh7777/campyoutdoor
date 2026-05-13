import 'package:flutter/material.dart';
import 'package:pfe_app/config/api_config.dart';
import 'dart:convert';

class OutingModel {
  final int id;
  final String titre;
  final String? localisation;
  final String? dateSortie;
  final String? heure;
  final int? participants;
  final int? maxParticipants;
  final String? organisateurNom;
  final String? status;
  final String? description;
  final int? organizerId;
  final double? prix;
  final List<String> images;
  final double rating;
  final int reviewCount;

  OutingModel({
    required this.id,
    required this.titre,
    this.localisation,
    this.dateSortie,
    this.heure,
    this.participants,
    this.maxParticipants,
    this.organisateurNom,
    this.status,
    this.description,
    this.organizerId,
    this.prix,
    this.images = const [],
    this.rating = 0.0,
    this.reviewCount = 0,
  });

  factory OutingModel.fromJson(Map<String, dynamic> json) {
    List<String> images = [];
    final rawImages = json['images'] ?? json['image_url'];
    
    if (rawImages != null) {
      if (rawImages is List) {
        images = rawImages.map((e) => e.toString()).toList();
      } else if (rawImages is String && rawImages.isNotEmpty) {
        // Handle potential string encoded JSON or comma separated
        if (rawImages.startsWith('[') && rawImages.endsWith(']')) {
          try {
            final decoded = jsonDecode(rawImages);
            if (decoded is List) {
              images = decoded.map((e) => e.toString()).toList();
            }
          } catch (_) {
            images = [rawImages];
          }
        } else {
          images = rawImages.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
        }
      }
    }

    return OutingModel(
      id: json['id'] as int? ?? 0,
      titre: json['titre'] as String? ?? '',
      localisation: json['localisation'] as String?,
      dateSortie: json['date_sortie'] as String?,
      heure: json['heure'] as String?,
      participants: json['participants'] as int?,
      maxParticipants: json['max_participants'] as int?,
      organisateurNom: json['organisateur_nom'] as String?,
      status: json['status'] as String?,
      description: json['description'] as String?,
      organizerId: json['organisateur_id'] as int?,
      prix: double.tryParse(json['prix']?.toString() ?? '0.0'),
      images: images,
      rating: double.tryParse(json['avg_rating']?.toString() ?? '0.0') ?? 0.0,
      reviewCount: int.tryParse(json['review_count']?.toString() ?? '0') ?? 0,
    );
  }

  IconData get icon {
    final title = titre.toLowerCase();
    if (title.contains('plage') || title.contains('mer')) return Icons.beach_access;
    if (title.contains('désert') || title.contains('sahara')) return Icons.wb_sunny;
    if (title.contains('forêt') || title.contains('bois')) return Icons.forest;
    if (title.contains('randonnée') || title.contains('parc')) return Icons.park;
    return Icons.terrain;
  }

  Color get color {
    final title = titre.toLowerCase();
    if (title.contains('plage') || title.contains('mer')) return Colors.blue;
    if (title.contains('désert') || title.contains('sahara')) return Colors.orange;
    if (title.contains('forêt') || title.contains('bois')) return Colors.green;
    if (title.contains('randonnée') || title.contains('parc')) return Colors.teal;
    return Colors.brown;
  }

  String getFirstImageUrl() {
    if (images.isEmpty) return '';
    return ApiConfig.normalizeUrl(images[0]);
  }
}

// class hedhi fiha les models mta3 outing, ken 7ab tbadl chi haja mta3 lapp, badlha houni w bech ykoun effect 3la kol les fichiers li yesta3mlouha.