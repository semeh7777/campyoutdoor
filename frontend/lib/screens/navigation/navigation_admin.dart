// Importe le package Flutter pour les widgets matériels
import 'package:flutter/material.dart';
// Importe le package pour la barre de navigation courbée
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
// Importe l'écran du tableau de bord admin
import 'package:pfe_app/screens/adminScreens/admin_dashboard.dart';
// Importe l'écran des sorties admin
import 'package:pfe_app/screens/adminScreens/admin_outings.dart';
// Importe l'écran des rapports admin
import 'package:pfe_app/screens/adminScreens/admin_reports.dart';
// Importe l'écran des sites admin
import 'package:pfe_app/screens/adminScreens/admin_sites.dart';
// Importe l'écran des utilisateurs admin
import 'package:pfe_app/screens/adminScreens/admin_users.dart';
// Importe l'écran de profil
import 'package:pfe_app/screens/profile/profile.dart';

// Définit la classe NavigationAdmin comme un widget avec état
class NavigationAdmin extends StatefulWidget {
  // Constructeur constant
  const NavigationAdmin({super.key});

  // Surcharge createState
  @override
  State<NavigationAdmin> createState() => _NavigationAdminState();
}

// Définit l'état privé de NavigationAdmin
class _NavigationAdminState extends State<NavigationAdmin> {
  // Index de la page sélectionnée
  int _selectedIndex = 0;

  // Liste des pages pour la navigation
  final List<Widget> _pages = [
    // Page du tableau de bord
    const AdminDashboard(),
    // Page des utilisateurs
    const AdminUsers(),
    // Page des sites
    const AdminSites(),
    // Page des sorties
    const AdminOutings(),
    // Page des rapports
    const AdminReports(),
    // Page du profil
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
          // Icône du tableau de bord
          Icon(Icons.dashboard, size: 30, color: Colors.white),
          // Icône des utilisateurs
          Icon(Icons.people, size: 30, color: Colors.white),
          // Icône des sites
          Icon(Icons.location_on, size: 30, color: Colors.white),
          // Icône des sorties
          Icon(Icons.calendar_today, size: 30, color: Colors.white),
          // Icône des rapports
          Icon(Icons.assessment, size: 30, color: Colors.white),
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