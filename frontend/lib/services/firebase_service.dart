import 'package:firebase_core/firebase_core.dart'; // hedhi bech tist3mil firebase fi lapp, w bech tist3mil firebase messaging bech taamel push notifications. Fiha zeda fonction initialize li tist3milha fi main.dart bech tinitialize firebase w trequesti permissions mta3 notifications w taamel token management.
import 'package:firebase_messaging/firebase_messaging.dart'; // bech tist3mil firebase messaging bech taamel push notifications. Fiha zeda fonction initialize li tist3milha fi main.dart bech tinitialize firebase w trequesti permissions mta3 notifications w taamel token management.
import 'package:flutter/material.dart';
import 'package:pfe_app/services/api_service.dart';
import 'package:pfe_app/services/auth_service.dart';

class FirebaseService { //service mta3 firebase li fih les fonctions mta3 initialize w _saveTokenToBackend bech nesta3milhom fi main.dart bech tinitialize firebase w trequesti permissions mta3 notifications w taamel token management. Fiha zeda fonction _saveTokenToBackend li tist3milha bech tab3ath token mta3 fcm lel backend w tassociateha bel user li mawjoud fi shared_preferences.
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async { //fonction mta3 initialize, tist3milha fi main.dart bech tinitialize firebase w trequesti permissions mta3 notifications w taamel token management. Fiha zeda token management li tab3ath token mta3 fcm lel backend w tassociateha bel user li mawjoud fi shared_preferences.
     await Firebase.initializeApp(); //Initialize Firebase

   
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    ); //Request Permissions

    if (settings.authorizationStatus == AuthorizationStatus.authorized) { //tverifi ken user 3tana permissions mta3 notifications
      debugPrint('User granted notification permissions');

     
      String? token = await _messaging.getToken();
      if (token != null) {
        _saveTokenToBackend(token);
      } // test3mil getToken bech tjib token mta3 fcm w tchecki ken mawjouda, ki ykoun mawjouda taamel save lel backend bech tassociateha bel user li mawjoud fi shared_preferences

    
      _messaging.onTokenRefresh.listen(_saveTokenToBackend); // tist3mil onTokenRefresh bech tisma3 lel token refresh events w taamel save lel backend bech tassociateha bel user li mawjoud fi shared_preferences

      FirebaseMessaging.onMessage.listen((RemoteMessage message) { // tist3mil onMessage bech tisma3 lel messages li yjiyou waqt li lapp fi foreground w taamel debug print lel message data w notification
        debugPrint('Got a message whilst in the foreground!');
        debugPrint('Message data: ${message.data}');

        if (message.notification != null) { // tchecki ken message fiha notification w taamel debug print lel notification
          debugPrint('Message also contained a notification: ${message.notification}');
        }
      });
    }
  }

  static Future<void> _saveTokenToBackend(String token) async { //fonction mta3 _saveTokenToBackend, tist3milha bech tab3ath token mta3 fcm lel backend w tassociateha bel user li mawjoud fi shared_preferences. Fiha zeda error handling bech tprinti error ken fama mouchkla waqt tab3ath token lel backend.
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

