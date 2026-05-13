import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/outing_model.dart';
import '../services/api_service.dart';

class SortieProvider with ChangeNotifier {
  List<OutingModel> _sorties = [];
  bool _isLoading = false;
  String? _error;

  List<OutingModel> get sorties => _sorties;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> createSortie(Map<String, dynamic> data) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await ApiService.post('/sorties', data);
      if (response.statusCode == 201 || response.statusCode == 200) {
        await fetchSorties(); // Refresh list
        return true;
      } else {
        _setError("Erreur serveur: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  Future<void> fetchSorties() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get('/sorties');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _sorties = data.map((json) => OutingModel.fromJson(json)).toList();
      } else {
        _error = 'Failed to load sorties: ${response.statusCode}';
      }
    } catch (e) {
      _error = 'Error fetching sorties: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<OutingModel?> getSortieById(int id) async {
    try {
      final response = await ApiService.get('/sorties/$id');
      if (response.statusCode == 200) {
        return OutingModel.fromJson(jsonDecode(response.body));
      }
    } catch (e) {
      print('Error fetching sortie details: $e');
    }
    return null;
  }
}
