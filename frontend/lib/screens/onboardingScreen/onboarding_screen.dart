// Importe le package Flutter pour les widgets matériels
import 'package:flutter/material.dart';
// Importe le package pour les animations Flutter
import 'package:flutter_animate/flutter_animate.dart';
// Importe l'écran de connexion
import 'package:pfe_app/screens/auth/login_screen.dart';

// Définit la classe OnboardingScreen comme un widget avec état
class OnboardingScreen extends StatefulWidget {
  // Constructeur constant pour OnboardingScreen
  const OnboardingScreen({super.key});

  // Surcharge createState pour créer l'état
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

// Définit l'état privé de OnboardingScreen
class _OnboardingScreenState extends State<OnboardingScreen> {
  // Contrôleur pour le PageView
  final PageController _pageController = PageController();
  // Index de la page actuelle
  int _currentPage = 0;

  // Liste des données des pages d'intégration
  final List<_OnboardingPageData> _pages = const [
    // Première page : Vos tâches
    _OnboardingPageData(
      title: 'Your Tasks',
      description: 'Stay organized for your trips. Plan activities and never miss what matters.',
      icon: Icons.checklist_rounded,
    ),
    // Deuxième page : Capturer des souvenirs
    _OnboardingPageData(
      title: 'Capture Memories',
      description: 'Take photos of your favorite spots and keep them in one place.',
      icon: Icons.photo_camera_rounded,
    ),
    // Troisième page : Suivre la condition physique
    _OnboardingPageData(
      title: 'Track Fitness',
      description: 'Follow your outdoor activities and keep an eye on your progress.',
      icon: Icons.fitness_center_rounded,
    ),
    // Quatrième page : Campy Outdoors
    _OnboardingPageData(
      title: 'Campy Outdoors',
      description: 'Discover camping spots, organize outings and enjoy nature.',
      icon: Icons.terrain_rounded,
    ),
  ];

  // Surcharge dispose pour nettoyer les ressources
  @override
  void dispose() {
    // Dispose le contrôleur de page
    _pageController.dispose();
    // Appelle dispose de la classe parente
    super.dispose();
  }

  // Surcharge build pour construire l'interface utilisateur
  @override
  Widget build(BuildContext context) {
    // Retourne un Scaffold
    return Scaffold(
      // Corps du Scaffold
      body: Container(
        // Décoration du conteneur
        decoration: const BoxDecoration(
          // Gradient linéaire
          gradient: LinearGradient(
            // Point de départ
            begin: Alignment.topCenter,
            // Point d'arrivée
            end: Alignment.bottomCenter,
            // Couleurs du gradient
            colors: [
              Color(0xFF2E7D32),
              Color(0xFF1B5E20),
              Color(0xFF0C140C),
            ],
          ),
        ),
        // Enfant du conteneur : SafeArea
        child: SafeArea(
          // Enfant de SafeArea : Colonne
          child: Column(
            // Enfants de la colonne
            children: [
              // Construit l'en-tête
              _buildHeader(),
              // Élément étendu pour le PageView
              Expanded(
                // Enfant : PageView.builder
                child: PageView.builder(
                  // Contrôleur de page
                  controller: _pageController,
                  // Nombre d'éléments
                  itemCount: _pages.length,
                  // Callback pour changement de page
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  // Constructeur d'éléments
                  itemBuilder: (context, index) => _buildPage(_pages[index], index),
                ),
              ),
              // Construit le pied de page centré
              _buildCenteredFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // Méthode pour construire l'en-tête
  Widget _buildHeader() {
    // Retourne un Padding
    return Padding(
      // Padding symétrique horizontal et vertical
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      // Enfant : Row
      child: Row(
        // Alignement principal à la fin
        mainAxisAlignment: MainAxisAlignment.end,
        // Enfants de la Row
        children: [
          // TextButton pour passer
          TextButton(
            // Callback pour sauter à la dernière page
            onPressed: () => _pageController.jumpToPage(_pages.length - 1),
            // Enfant : Text
            child: const Text(
              "Passer",
              // Style du texte
              style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  // Méthode pour construire une page
  Widget _buildPage(_OnboardingPageData page, int index) {
    // Vérifie si c'est la page actuelle
    final isCurrent = _currentPage == index;
    // Retourne un Padding
    return Padding(
      // Padding symétrique horizontal
      padding: const EdgeInsets.symmetric(horizontal: 40),
      // Enfant : Column
      child: Column(
        // Alignement principal au centre
        mainAxisAlignment: MainAxisAlignment.center,
        // Enfants de la colonne
        children: [
          // Conteneur pour l'icône
          Container(
            // Largeur
            width: 200,
            // Hauteur
            height: 200,
            // Décoration
            decoration: BoxDecoration(
              // Couleur avec opacité
              color: Colors.white.withOpacity(0.1),
              // Forme circulaire
              shape: BoxShape.circle,
              // Bordure
              border: Border.all(color: Colors.white24),
            ),
            // Enfant : Icon
            child: Icon(page.icon, size: 100, color: Colors.white),
          )
          // Anime le conteneur si c'est la page actuelle
          .animate(target: isCurrent ? 1 : 0)
          // Animation de fondu
          .fade(duration: 600.ms)
          // Animation d'échelle avec délai
          .scale(delay: 200.ms, curve: Curves.easeOutBack),
          // Espace vertical
          const SizedBox(height: 60),
          // Texte du titre
          Text(
            page.title,
            // Alignement centré
            textAlign: TextAlign.center,
            // Style du texte
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
          // Anime le texte si c'est la page actuelle
          ).animate(target: isCurrent ? 1 : 0).fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
          // Espace vertical
          const SizedBox(height: 20),
          // Texte de description
          Text(
            page.description,
            // Alignement centré
            textAlign: TextAlign.center,
            // Style du texte
            style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.8), height: 1.5),
          // Anime le texte si c'est la page actuelle
          ).animate(target: isCurrent ? 1 : 0).fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  // Méthode pour construire le pied de page centré
  Widget _buildCenteredFooter() {
    // Vérifie si c'est la dernière page
    bool isLast = _currentPage == _pages.length - 1;
    // Vérifie si c'est la première page
    bool isFirst = _currentPage == 0;

    // Style commun pour les deux boutons
    final buttonStyle = ElevatedButton.styleFrom(
      // Couleur de fond
      backgroundColor: Colors.white,
      // Couleur du texte
      foregroundColor: const Color(0xFF1B5E20),
      // Padding
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      // Forme
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      // Élévation
      elevation: 2,
    );

    // Retourne un Padding
    return Padding(
      // Padding symétrique
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      // Enfant : Stack
      child: Stack(
        // Alignement au centre
        alignment: Alignment.center,
        // Enfants du Stack
        children: [
          // BOUTON PRÉCÉDENT
          Align(
            // Alignement à gauche
            alignment: Alignment.centerLeft,
            // Enfant : Opacity
            child: Opacity(
              // Opacité basée sur isFirst
              opacity: isFirst ? 0.0 : 1.0,
              // Enfant : ElevatedButton
              child: ElevatedButton(
                // Callback pour page précédente
                onPressed: isFirst ? null : () => _pageController.previousPage(duration: 400.ms, curve: Curves.easeInOut),
                // Style
                style: buttonStyle,
                // Enfant : Text
                child: const Text("Précédent", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ),

          // INDICATEURS CENTRÉS
          Row(
            // Taille principale minimale
            mainAxisSize: MainAxisSize.min,
            // Enfants : génère des indicateurs
            children: List.generate(
              _pages.length,
              (index) => AnimatedContainer(
                // Durée de l'animation
                duration: const Duration(milliseconds: 300),
                // Marge
                margin: const EdgeInsets.symmetric(horizontal: 4),
                // Hauteur
                height: 8,
                // Largeur basée sur la page actuelle
                width: _currentPage == index ? 24 : 8,
                // Décoration
                decoration: BoxDecoration(
                  // Couleur basée sur la page actuelle
                  color: _currentPage == index ? Colors.white : Colors.white24,
                  // Rayon des bordures
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),

          // BOUTON SUIVANT
          Align(
            // Alignement à droite
            alignment: Alignment.centerRight,
            // Enfant : ElevatedButton
            child: ElevatedButton(
              // Callback pour naviguer
              onPressed: () {
                // Si dernière page, naviguer vers Login
                if (isLast) {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Login()));
                } else {
                  // Sinon, page suivante
                  _pageController.nextPage(duration: 400.ms, curve: Curves.easeInOut);
                }
              },
              // Style
              style: buttonStyle,
              // Enfant : AnimatedSwitcher
              child: AnimatedSwitcher(
                // Durée
                duration: 300.ms,
                // Enfant : Text
                child: Text(
                  // Texte basé sur isLast
                  isLast ? "Log In" : "Suivant",
                  // Clé pour l'animation
                  key: ValueKey(isLast),
                  // Style
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Classe de données pour les pages d'intégration
class _OnboardingPageData {
  // Titre de la page
  final String title;
  // Description de la page
  final String description;
  // Icône de la page
  final IconData icon;
  // Constructeur constant
  const _OnboardingPageData({required this.title, required this.description, required this.icon});
}