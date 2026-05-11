/// Constantes globales de l'application Campy Outdoors
class AppConstants {
  AppConstants._();

  static const String appName = 'Campy Outdoors';
  static const String appVersion = '1.0.0';

  // SharedPrefs Keys
  static const String keyAuthToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyUserRole = 'user_role';

  // Roles
  static const String roleAdmin = 'admin';
  static const String roleUser = 'user';

  // Validation
  static final RegExp emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
}
