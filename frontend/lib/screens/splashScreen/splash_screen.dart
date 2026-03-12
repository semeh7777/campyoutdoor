// Importe la bibliothèque pour les timers asynchrones
import 'dart:async';
// Importe le package Flutter pour les widgets matériels
import 'package:flutter/material.dart';
// Importe le package pour les animations Flutter
import 'package:flutter_animate/flutter_animate.dart';
// Importe l'écran d'intégration de l'application
import 'package:pfe_app/screens/onboardingScreen/onboarding_screen.dart'; // Importation nécessaire
// Définit la classe SplashScreen comme un widget avec état
class SplashScreen extends StatefulWidget {
  // Constructeur constant pour SplashScreen
  const SplashScreen({super.key});

  // Surcharge la méthode createState pour créer l'état
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// Définit l'état privé de SplashScreen
class _SplashScreenState extends State<SplashScreen> {
  // Surcharge initState pour initialiser l'état
  @override
  void initState() {
    // Appelle initState de la classe parente
    super.initState();
    // Crée un timer de 6 secondes
    Timer(
      const Duration(seconds: 6), 
      () {
        // Vérifie si le widget est monté avant de naviguer
        if (mounted) {
          // Navigue vers l'écran d'intégration en remplaçant l'écran actuel
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const OnboardingScreen()),
          );
        }
      },
    );
  }

  // Surcharge build pour construire l'interface utilisateur
  @override
  Widget build(BuildContext context) {
    // Retourne un Scaffold pour la structure de base
    return Scaffold(
      // Définit le corps du Scaffold
      body: Stack(
        // Liste des enfants du Stack
        children: [
          // Fond dégradé plus profond
          Container(
            // Définit la décoration du conteneur
            decoration: BoxDecoration(
              // Crée un gradient linéaire
              gradient: LinearGradient(
                // Point de départ du gradient
                begin: Alignment.topCenter,
                // Point d'arrivée du gradient
                end: Alignment.bottomCenter,
                // Couleurs du gradient
                colors: [
                  Colors.green.shade400,
                  const Color(0xFF1B5E20),
                  const Color(0xFF0A1A0B),
                ],
              ),
            ),
          ),
          
          // Décoration d'arrière-plan (Cercles subtils)
          Positioned(
            // Position en haut à gauche avec décalage
            top: -50,
            right: -50,
            // Enfant : un cercle avec opacité
            child: CircleAvatar(
              // Rayon du cercle
              radius: 100,
              // Couleur de fond avec opacité
              backgroundColor: Colors.white.withOpacity(0.05),
            ),
          ),

          // Centre le contenu principal
          Center(
            // Colonne pour aligner verticalement
            child: Column(
              // Alignement principal au centre
              mainAxisAlignment: MainAxisAlignment.center,
              // Liste des enfants de la colonne
              children: [
                // Icône avec animation de "respiration" et apparition
                const Icon(
                  // Icône de forêt
                  Icons.forest_rounded,
                  // Taille de l'icône
                  size: 120,
                  // Couleur blanche
                  color: Colors.white,
                )
                    // Anime l'icône avec répétition et inversion
                    .animate(onPlay: (controller) => controller.repeat(reverse: true))
                    // Animation d'échelle pour l'effet de respiration
                    .scale(
                      // Durée de l'animation
                      duration: 2.seconds,
                      // Échelle de départ
                      begin: const Offset(1, 1),
                      // Échelle d'arrivée
                      end: const Offset(1.1, 1.1),
                      // Courbe d'animation
                      curve: Curves.easeInOut,
                    )
                    // Deuxième animation pour l'entrée
                    .animate() // Deuxième animation pour l'entrée
                    // Animation de fondu en entrée
                    .fadeIn(duration: 800.ms)
                    // Animation de glissement vertical
                    .slideY(begin: 0.3, end: 0),

                // Espace vertical
                const SizedBox(height: 24),

                // Texte avec espacement de lettres moderne
                Text(
                  // Texte du titre
                  'CAMPY OUTDOORS',
                  // Style du texte basé sur le thème
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        // Couleur blanche
                        color: Colors.white,
                        // Poids de la police
                        fontWeight: FontWeight.w900,
                        // Espacement des lettres
                        letterSpacing: 4,
                      ),
                )
                    // Anime le texte
                    .animate()
                    // Animation de fondu avec délai
                    .fadeIn(delay: 400.ms, duration: 800.ms)
                    // Animation de glissement vertical
                    .slideY(begin: 0.5, end: 0),

                // Espace vertical
                const SizedBox(height: 8),
                
                // Sous-titre élégant
                Text(
                  // Texte du sous-titre
                  'Explorez la nature sauvage',
                  // Style du texte
                  style: TextStyle(
                    // Couleur avec opacité
                    color: Colors.white.withOpacity(0.7),
                    // Taille de la police
                    fontSize: 16,
                    // Espacement des lettres
                    letterSpacing: 1.2,
                  ),
                // Anime le sous-titre
                ).animate().fadeIn(delay: 800.ms),

                // Espace vertical
                const SizedBox(height: 60),

                // Indicateur de progression plus fin et moderne
                SizedBox(
                  // Largeur fixe
                  width: 40,
                  // Hauteur fixe
                  height: 40,
                  // Enfant : indicateur circulaire
                  child: CircularProgressIndicator(
                    // Épaisseur du trait
                    strokeWidth: 2,
                    // Couleur de l'indicateur
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withOpacity(0.8),
                    ),
                  ),
                // Anime l'indicateur
                ).animate().fadeIn(delay: 1200.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }
}