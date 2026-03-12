import 'dart:convert';
import 'package:pfe_app/models/outing_model.dart';
import 'package:pfe_app/services/api_service.dart';

/// Contrôleur pour la gestion des sorties.
class OutingController {
  OutingController._();

  static final OutingController instance = OutingController._();

  // ─── Fetch All ────────────────────────────────────────────────────────────

  /// Récupère toutes les sorties depuis l'API.
  Future<List<OutingModel>> getAllOutings() async {
    try {
      final response = await ApiService.get('/sorties');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => OutingModel.fromJson(json)).toList();
      }
    } catch (e) {
      print('OutingController.getAllOutings error: $e');
    }
    return [];
  }

  // ─── Create ───────────────────────────────────────────────────────────────

  /// Crée une nouvelle sortie.
  Future<bool> createOuting(Map<String, dynamic> outingData) async {
    try {
      final response = await ApiService.post('/sorties', outingData);
      return response.statusCode == 201;
    } catch (e) {
      print('OutingController.createOuting error: $e');
      return false;
    }
  }

  // ─── Update ───────────────────────────────────────────────────────────────

  /// Met à jour une sortie existante.
  Future<bool> updateOuting(int id, Map<String, dynamic> outingData) async {
    try {
      final response = await ApiService.put('/sorties/$id', outingData);
      return response.statusCode == 200;
    } catch (e) {
      print('OutingController.updateOuting error: $e');
      return false;
    }
  }

  // ─── Delete ───────────────────────────────────────────────────────────────

  /// Supprime une sortie.
  Future<bool> deleteOuting(int id) async {
    try {
      final response = await ApiService.delete('/sorties/$id');
      return response.statusCode == 200;
    } catch (e) {
      print('OutingController.deleteOuting error: $e');
      return false;
    }
  }
}
