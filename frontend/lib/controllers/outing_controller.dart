import 'dart:convert';
import 'package:pfe_app/models/outing_model.dart';
import 'package:pfe_app/services/api_service.dart';

class OutingController {
  OutingController._();
  static final OutingController instance = OutingController._();

  Future<List<OutingModel>> getAllOutings() async {
    final response = await ApiService.get('/sorties');
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((e) => OutingModel.fromJson(e)).toList();
    }
    return [];
  }

  Future<bool> createOuting(Map<String, dynamic> data) async {
    final response = await ApiService.post('/sorties', data);
    return response.statusCode == 201;
  }

  Future<bool> updateOuting(int id, Map<String, dynamic> data) async {
    final response = await ApiService.put('/sorties/$id', data);
    return response.statusCode == 200;
  }

  Future<bool> deleteOuting(int id) async {
    final response = await ApiService.delete('/sorties/$id');
    return response.statusCode == 200;
  }
}
