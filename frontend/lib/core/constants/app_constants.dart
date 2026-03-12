/// Constantes globales de l'application Campy Outdoors

class AppConstants {
  AppConstants._();

  // ─── App Info ─────────────────────────────────────────────────────────────
  static const String appName = 'Campy Outdoors';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Explorez la nature sauvage';

  // ─── SharedPreferences Keys ───────────────────────────────────────────────
  static const String keyAuthToken = 'auth_token';
  static const String keyUserId = 'user_id';
  static const String keyUserName = 'user_name';
  static const String keyUserEmail = 'user_email';
  static const String keyUserRole = 'user_role';
  static const String keyDarkMode = 'darkMode';

  // ─── User Roles ───────────────────────────────────────────────────────────
  static const String roleAdmin = 'admin';
  static const String roleUser = 'user';

  // ─── Timeouts & Durations ─────────────────────────────────────────────────
  static const Duration splashDuration = Duration(seconds: 6);
  static const Duration animationFast = Duration(milliseconds: 300);
  static const Duration animationMedium = Duration(milliseconds: 600);
  static const Duration animationSlow = Duration(milliseconds: 1200);

  // ─── Validation ───────────────────────────────────────────────────────────
  static final RegExp emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  static final RegExp passwordRegex = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$',
  );

  // ─── Pagination ───────────────────────────────────────────────────────────
  static const int defaultPageSize = 20;
}
