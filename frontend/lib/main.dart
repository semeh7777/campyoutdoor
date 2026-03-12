// Importe le package Flutter pour les widgets matériels
import 'package:flutter/material.dart';
// Importe l'écran de démarrage de l'application
import 'package:pfe_app/screens/splashScreen/splash_screen.dart';
// Importe le package pour les préférences partagées
import 'package:shared_preferences/shared_preferences.dart';

// Déclare un notificateur de valeur pour le mode de thème, initialisé en mode clair
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

// Fonction principale asynchrone qui initialise l'application
void main() async {
  // Assure que les liaisons Flutter sont initialisées avant d'utiliser des plugins
  WidgetsFlutterBinding.ensureInitialized();
  // Obtient une instance des préférences partagées
  final prefs = await SharedPreferences.getInstance();
  // Récupère la valeur booléenne pour le mode sombre, par défaut false
  final isDark = prefs.getBool('darkMode') ?? false;
  // Définit le mode de thème en fonction de la préférence
  themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
  // Lance l'application avec le widget MyApp
  runApp(const MyApp());
  // Fin de la fonction main
}

// Définit la classe principale de l'application, un widget sans état
class MyApp extends StatelessWidget {
  // Constructeur constant pour MyApp
  const MyApp({super.key});

  // Surcharge la méthode build pour construire l'interface utilisateur
  @override
  // Méthode build qui retourne le widget à afficher
  Widget build(BuildContext context) {
    // Retourne un ValueListenableBuilder qui écoute les changements de thème
    return ValueListenableBuilder<ThemeMode>(
      // Le notificateur de valeur à écouter
      valueListenable: themeNotifier,
      // Le constructeur qui reconstruit le widget quand la valeur change
      builder: (_, ThemeMode currentMode, __) {
        // Retourne l'application Material avec les thèmes configurés
        return MaterialApp(
          // Désactive la bannière de débogage
          debugShowCheckedModeBanner: false,
          // Titre de l'application
          title: 'PFE App',
          // Thème clair
          theme: ThemeData.light(),
          // Thème sombre
          darkTheme: ThemeData.dark(),
          // Mode de thème actuel
          themeMode: currentMode,
          // Écran d'accueil de l'application
          home: const SplashScreen(),
        // Fin de MaterialApp
        );
      // Fin du builder de ValueListenableBuilder
      },
    // Fin de ValueListenableBuilder
    );
  // Fin de la méthode build
  }
  // Fin de la classe MyApp
}
