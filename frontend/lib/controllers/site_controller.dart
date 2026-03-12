import 'dart:convert';
import 'package:pfe_app/models/site_model.dart';
import 'package:pfe_app/services/api_service.dart';

/// Contrôleur pour la gestion des sites de camping.
class SiteController {
  SiteController._();

  static final SiteController instance = SiteController._();

  // ─── Fetch All ────────────────────────────────────────────────────────────

  /// Récupère tous les sites depuis l'API.
  Future<List<SiteModel>> getAllSites() async {
    try {
      final response = await ApiService.get('/sites');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => SiteModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('SiteController.getAllSites error: $e');
    }
    return [];
  }

  // ─── Fetch One ────────────────────────────────────────────────────────────

  /// Récupère un site par son ID.
  Future<SiteModel?> getSiteById(int id) async {
    try {
      final response = await ApiService.get('/sites/$id');
      if (response.statusCode == 200) {
        return SiteModel.fromJson(jsonDecode(response.body));
      }
    } catch (e) {
      print('SiteController.getSiteById error: $e');
    }
    return null;
  }

  // ─── Create ───────────────────────────────────────────────────────────────

  /// Crée un nouveau site.
  Future<bool> createSite(Map<String, dynamic> siteData) async {
    try {
      final response = await ApiService.post('/sites', siteData);
      return response.statusCode == 201;
    } catch (e) {
      print('SiteController.createSite error: $e');
      return false;
    }
  }

  // ─── Update ───────────────────────────────────────────────────────────────

  /// Met à jour un site existant.
  Future<bool> updateSite(int id, Map<String, dynamic> siteData) async {
    try {
      final response = await ApiService.put('/sites/$id', siteData);
      return response.statusCode == 200;
    } catch (e) {
      print('SiteController.updateSite error: $e');
      return false;
    }
  }

  // ─── Delete ───────────────────────────────────────────────────────────────

  /// Supprime un site.
  Future<bool> deleteSite(int id) async {
    try {
      final response = await ApiService.delete('/sites/$id');
      return response.statusCode == 200;
    } catch (e) {
      print('SiteController.deleteSite error: $e');
      return false;
    }
  }
}
