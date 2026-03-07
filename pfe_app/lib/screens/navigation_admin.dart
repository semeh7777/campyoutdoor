import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:pfe_app/screens/admin_dashboard.dart';
import 'package:pfe_app/screens/admin_outings.dart';
import 'package:pfe_app/screens/admin_reports.dart';
import 'package:pfe_app/screens/admin_sites.dart';
import 'package:pfe_app/screens/admin_users.dart';
import 'package:pfe_app/screens/profile.dart';


class NavigationAdmin extends StatefulWidget {
  const NavigationAdmin({super.key});

  @override
  State<NavigationAdmin> createState() => _NavigationAdminState();
}

class _NavigationAdminState extends State<NavigationAdmin> {
  int _selectedIndex = 0;

  // Liste des pages
  final List<Widget> _pages = [
    const AdminDashboard(),
    const AdminUsers(),
    const AdminSites(),
    const AdminOutings(),
    const AdminReports(),
    const Profile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ExtendBody permet à la barre de navigation d'être transparente sur les bords 
      // et au contenu de passer derrière si nécessaire
      extendBody: true, 
      body: _pages[_selectedIndex],
      bottomNavigationBar: CurvedNavigationBar(
        index: _selectedIndex,
        height: 60.0,
        items: const <Widget>[
          Icon(Icons.dashboard, size: 30, color: Colors.white),
          Icon(Icons.people, size: 30, color: Colors.white),
          Icon(Icons.location_on, size: 30, color: Colors.white),
          Icon(Icons.calendar_today, size: 30, color: Colors.white),
          Icon(Icons.assessment, size: 30, color: Colors.white),
          Icon(Icons.person, size: 30, color: Colors.white),
        ],
        color: const Color.fromARGB(255, 15, 46, 9), // Couleur de la barre
        buttonBackgroundColor: const Color.fromARGB(255, 22, 101, 20), // Couleur du bouton central surélevé
        backgroundColor: Colors.transparent, // Couleur de fond derrière la barre
        animationCurve: Curves.easeInOut,
        animationDuration: const Duration(milliseconds: 300),
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        letIndexChange: (index) => true,
      ),
    );
  }
}