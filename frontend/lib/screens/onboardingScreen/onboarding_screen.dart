import 'package:flutter/material.dart'; // Flutter UI basic widgets
import 'package:flutter_animate/flutter_animate.dart'; // hedha package mta3 animations
import 'package:pfe_app/screens/auth/login_screen.dart'; // page login import

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();// rabt m3a state class
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController(); // controller mta3 page view
  int _currentPage = 0; // index mta3 page eli 3andna tawa

  final List<_OnboardingPageData> _pages = const [ // données mta3 les pages d'onboarding
    _OnboardingPageData(
      title: 'Your Tasks',
      description: 'Stay organized for your trips. Plan activities and never miss what matters.',
      icon: Icons.checklist_rounded,
    ),
    _OnboardingPageData(
      title: 'Capture Memories',
      description: 'Take photos of your favorite spots and keep them in one place.',
      icon: Icons.photo_camera_rounded,
    ),
    _OnboardingPageData(
      title: 'Track Fitness',
      description: 'Follow your outdoor activities and keep an eye on your progress.',
      icon: Icons.fitness_center_rounded,
    ),
    _OnboardingPageData(
      title: 'Campy Outdoors',
      description: 'Discover camping spots, organize outings and enjoy nature.',
      icon: Icons.terrain_rounded,
    ),
  ];

  @override
  void dispose() { // tetfassa5 awel ma page tthall
    _pageController.dispose(); // t3ayet lel dispose mta3 Flutter par defaut
    super.dispose(); 
  }

  @override
  Widget build(BuildContext context) { // build UI mta3 page
    return Scaffold( // structure principale mta3 screen
      body: Container( // background gradient
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2E7D32),
              Color(0xFF1B5E20),
              Color(0xFF0C140C),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(), // header mta3 page
              Expanded( // page view mta3 contenu
                child: PageView.builder(
                  controller: _pageController, // controller mta3 page view
                  itemCount: _pages.length, // nombre de pages
                  onPageChanged: (index) => setState(() => _currentPage = index), // mise à jour de l'index courant
                  itemBuilder: (context, index) => _buildPage(_pages[index], index), // build chaque page
                ),
              ),
              _buildCenteredFooter(), // footer mta3 page
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() { // header mta3 page
    return Padding( // padding mta3 header
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end, // aligner le bouton à droite
        children: [
          TextButton( // bouton "Passer"
            onPressed: () => _pageController.jumpToPage(_pages.length - 1), // aller directement à la dernière page
            child: const Text(
              "Passer",
              style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(_OnboardingPageData page, int index) { // build chaque page d'onboarding
    final isCurrent = _currentPage == index; // vérifier si c'est la page courante pour les animations
    return Padding( // padding mta3 contenu de chaque page
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center, // centrer verticalement
        children: [
          Container( // icône de la page
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: Icon(page.icon, size: 100, color: Colors.white),
          )
          .animate(target: isCurrent ? 1 : 0) // animation pour faire apparaître l'icône avec un effet de respiration
          .fade(duration: 600.ms) // effet de fondu
          .scale(delay: 200.ms, curve: Curves.easeOutBack), // effet de zoom avec un léger rebond
          const SizedBox(height: 60),
          Text( // titre de la page
            page.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
          ).animate(target: isCurrent ? 1 : 0).fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 20),
          Text( // description de la page
            page.description,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.8), height: 1.5),
          ).animate(target: isCurrent ? 1 : 0).fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildCenteredFooter() { // footer mta3 page avec les boutons "Précédent" et "Suivant" et les indicateurs de page
    bool isLast = _currentPage == _pages.length - 1; // vérifier si c'est la dernière page pour changer le texte du bouton "Suivant" en "Log In"
    bool isFirst = _currentPage == 0; // vérifier si c'est la première page pour désactiver le bouton "Précédent"

    // Style commun pour les deux boutons
    final buttonStyle = ElevatedButton.styleFrom( // style commun pour les boutons
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF1B5E20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      elevation: 2, // légère ombre bech yebda plus visible
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30), // padding mta3 footer
      child: Stack( // nesta3mlou Stack bech najemou n7otou les boutons à gauche et à droite et les indicateurs au centre(stack kima 7it)
        alignment: Alignment.center,
        children: [
          // BOUTON PRÉCÉDENT
          Align(
            alignment: Alignment.centerLeft,
            child: Opacity(
              opacity: isFirst ? 0.0 : 1.0, // rendre le bouton invisible si c'est la première page
              child: ElevatedButton( // bouton "Précédent"
                onPressed: isFirst ? null : () => _pageController.previousPage(duration: 400.ms, curve: Curves.easeInOut), //thezna lel page l9bal
                style: buttonStyle,
                child: const Text("Précédent", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ),

          // INDICATEURS CENTRÉS
          Row(
            mainAxisSize: MainAxisSize.min, //hedhi bech ykoun juste la taille mta3 les indicateurs ma3neha ma ykounch espace supplémentaire
            children: List.generate( // générer les indicateurs en fonction du nombre de pages
              _pages.length,
              (index) => AnimatedContainer( // container animé pour les indicateurs bech ykoun plus fluide
                duration: const Duration(milliseconds: 300), // durée de l'animation
                margin: const EdgeInsets.symmetric(horizontal: 4), // espacement entre les indicateurs
                height: 8,
                width: _currentPage == index ? 24 : 8, // l'indicateur de la page courante houwa akber wehed 
                decoration: BoxDecoration(
                  color: _currentPage == index ? Colors.white : Colors.white24, //loun mta3 l'indicateur de la page courante houwa blanc pur w les autres sont plus clairs
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),

          // BOUTON SUIVANT
          Align( // aligner le bouton à droite
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {
                if (isLast) { // si c'est la dernière page, naviguer vers la page de login
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Login())); // remplacer la page d'onboarding par la page de login sans possibilité de revenir en arrière
                } else {
                  _pageController.nextPage(duration: 400.ms, curve: Curves.easeInOut); // sinon, aller à la page suivante
                }
              },
              style: buttonStyle,
              child: AnimatedSwitcher(
                duration: 300.ms,
                child: Text(
                  isLast ? "Log In" : "Suivant", // changer le texte du bouton en fonction de la page
                  key: ValueKey(isLast), // key bech AnimatedSwitcher y3raf ki ybadel le texte w yfassa5 l'ancien pour faire une transition fluide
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

class _OnboardingPageData { // classe pour stocker les données de chaque page d'onboarding
  final String title;
  final String description;
  final IconData icon;
  const _OnboardingPageData({required this.title, required this.description, required this.icon});
}