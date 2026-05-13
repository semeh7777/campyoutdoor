import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:pfe_app/provider/site_provider.dart';
import 'package:pfe_app/provider/sortie_provider.dart';
import 'package:pfe_app/provider/payment_provider.dart';
import 'package:pfe_app/screens/profile/profile.dart';
import 'package:pfe_app/theme/theme_notifier.dart';
import 'package:pfe_app/screens/splashScreen/splash_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => SiteProvider()),
        ChangeNotifierProvider(create: (_) => SortieProvider()),
        ChangeNotifierProvider(create: (_) => PaymentProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'PFE App',
          themeMode: mode,
          theme: ThemeData(
            colorSchemeSeed: Colors.green,
            brightness: Brightness.light,
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            colorSchemeSeed: Colors.green,
            brightness: Brightness.dark,
            useMaterial3: true,
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
