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
 


// class hedhi fiha les constantes globales mta3 lapp, ken 7ab tbadl chi haja mta3 lapp, badlha houni w bech ykoun effect 3la kol les fichiers li yesta3mlouha.