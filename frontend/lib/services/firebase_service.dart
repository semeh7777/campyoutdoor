/*
// VOUS DEVEZ AJOUTER CES DÉPENDANCES DANS pubspec.yaml :
// dependencies:
//   firebase_core: ^2.24.2
//   firebase_messaging: ^14.7.10

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:pfe_app/services/api_service.dart';
import 'package:pfe_app/services/auth_service.dart';

class FirebaseService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    // 1. Initialize Firebase
    // await Firebase.initializeApp(); // Nécessite google-services.json

    // 2. Request Permissions
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted notification permissions');

      // 3. Get Token and Save to Backend
      String? token = await _messaging.getToken();
      if (token != null) {
        _saveTokenToBackend(token);
      }

      // Listen for token refresh
      _messaging.onTokenRefresh.listen(_saveTokenToBackend);

      // 4. Handle Foreground Messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('Got a message whilst in the foreground!');
        debugPrint('Message data: ${message.data}');

        if (message.notification != null) {
          debugPrint('Message also contained a notification: ${message.notification}');
        }
      });
    }
  }

  static Future<void> _saveTokenToBackend(String token) async {
    try {
      final user = await AuthService.getCurrentUser();
      final userId = user['id'];
      if (userId != null) {
        await ApiService.post('/users/fcm-token', {
          'user_id': int.parse(userId),
          'token': token,
        });
        debugPrint('FCM Token saved to backend: $token');
      }
    } catch (e) {
      debugPrint('Error saving FCM token: $e');
    }
  }
}
*/
