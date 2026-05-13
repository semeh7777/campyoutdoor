import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class PaymentProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _error;

  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<String?> createCheckoutSession({
    required String type,
    required int id,
    required String userId,
    required double amount,
    required String name,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post('/payments/create-checkout-session', {
        'type': type,
        'id': id,
        'user_id': userId,
        'amount': amount,
        'name': name,
      });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['url'] as String;
      } else {
        final data = jsonDecode(response.body);
        _error = data['message'] ?? 'Error creating payment session';
        return null;
      }
    } catch (e) {
      _error = 'Connection error: $e';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
