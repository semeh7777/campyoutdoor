// Importe le package Flutter pour les widgets matériels
import 'package:flutter/material.dart';
// Importe le package pour la barre de navigation courbée
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
// Importe l'écran d'accueil
import 'package:pfe_app/screens/userScreens/home_screen.dart';
// Importe l'écran de profil
import 'package:pfe_app/screens/profile/profile.dart';
// Importe l'écran des messages
import 'package:pfe_app/screens/userScreens/messages.dart';
// Importe l'écran des sorties
import 'package:pfe_app/screens/userScreens/sorties.dart';
// Importe l'écran des sites
import 'package:pfe_app/screens/userScreens/sites.dart';

// Définit la classe Navigation comme un widget avec état
class Navigation extends StatefulWidget {
  // Constructeur constant
  const Navigation({super.key});

  // Surcharge createState
  @override
  State<Navigation> createState() => _NavigationState();
}

// Définit l'état privé de Navigation
class _NavigationState extends State<Navigation> {
  // Index de la page sélectionnée
  int _selectedIndex = 0;

  // Liste des pages
  final List<Widget> _pages = [
    // Onglet d'accueil
    const HomeTab(),
    // Écran des sites
    const Sites(),
    // Écran des sorties
    const Sorties(),
    // Écran des messages
    const Messages(),
    // Écran du profil
    const Profile(),
  ];

  // Surcharge build
  @override
  Widget build(BuildContext context) {
    // Retourne un Scaffold
    return Scaffold(
      // Étend le corps derrière la barre de navigation
      extendBody: true, 
      // Corps : page sélectionnée
      body: _pages[_selectedIndex],
      // Barre de navigation inférieure
      bottomNavigationBar: CurvedNavigationBar(
        // Index actuel
        index: _selectedIndex,
        // Hauteur de la barre
        height: 60.0,
        // Éléments de la barre
        items: const <Widget>[
          // Icône d'accueil
          Icon(Icons.home, size: 30, color: Colors.white),
          // Icône des sites
          Icon(Icons.location_on, size: 30, color: Colors.white),
          // Icône des sorties
          Icon(Icons.calendar_today, size: 30, color: Colors.white),
          // Icône des messages
          Icon(Icons.message, size: 30, color: Colors.white),
          // Icône du profil
          Icon(Icons.person, size: 30, color: Colors.white),
        ],
        // Couleur de la barre
        color: const Color.fromARGB(255, 15, 46, 9), // Couleur de la barre
        // Couleur du bouton surélevé
        buttonBackgroundColor: const Color.fromARGB(255, 22, 101, 20), // Couleur du bouton central surélevé
        // Couleur de fond transparente
        backgroundColor: Colors.transparent, // Couleur de fond derrière la barre
        // Courbe d'animation
        animationCurve: Curves.easeInOut,
        // Durée d'animation
        animationDuration: const Duration(milliseconds: 300),
        // Callback lors du tap
        onTap: (index) {
          // Met à jour l'index sélectionné
          setState(() {
            _selectedIndex = index;
          });
        },
        // Permet le changement d'index
        letIndexChange: (index) => true,
      ),
    );
  }
}