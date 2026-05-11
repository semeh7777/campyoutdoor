import 'dart:convert';
import 'package:pfe_app/models/site_model.dart';
import 'package:pfe_app/services/api_service.dart';

class SiteController {
  SiteController._();
  static final SiteController instance = SiteController._();

  Future<List<SiteModel>> getAllSites() async {
    final response = await ApiService.get('/sites');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => SiteModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<bool> createSite(Map<String, dynamic> data) async {
    final response = await ApiService.post('/sites', data);
    return response.statusCode == 201;
  }

  Future<bool> updateSite(int id, Map<String, dynamic> data) async {
    final response = await ApiService.put('/sites/$id', data);
    return response.statusCode == 200;
  }

  Future<bool> deleteSite(int id) async {
    final response = await ApiService.delete('/sites/$id');
    return response.statusCode == 200;
  }
}
