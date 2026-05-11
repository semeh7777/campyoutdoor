import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static const Color primaryColor = Color(0xFF27BA65);
  static const Color secondaryColor = Color(0xFF0F172A);
  static const Color greyColor = Color(0xFF64748B);

  static ThemeData get lightTheme {
    return ThemeData(
      primaryColor: primaryColor,
      scaffoldBackgroundColor: Colors.white,
      fontFamily: 'Inter',
      colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
    );
  }

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF27BA65), Color(0xFF1E8E4D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
