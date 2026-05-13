import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/site_model.dart';
import '../services/api_service.dart';

class SiteProvider with ChangeNotifier {
  List<SiteModel> _sites = [];
  bool _isLoading = false;
  String? _error;

  List<SiteModel> get sites => _sites;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchSites() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get('/sites');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        _sites = data.map((json) => SiteModel.fromJson(json)).toList();
      } else {
        _error = 'Failed to load sites: ${response.statusCode}';
      }
    } catch (e) {
      _error = 'Error fetching sites: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<SiteModel?> getSiteById(int id) async {
    try {
      final response = await ApiService.get('/sites/$id');
      if (response.statusCode == 200) {
        return SiteModel.fromJson(jsonDecode(response.body));
      }
    } catch (e) {
      print('Error fetching site details: $e');
    }
    return null;
  }
}
