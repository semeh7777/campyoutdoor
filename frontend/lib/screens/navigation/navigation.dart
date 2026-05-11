import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:pfe_app/screens/userScreens/home_screen.dart';
import 'package:pfe_app/screens/profile/profile.dart';
import 'package:pfe_app/screens/userScreens/messages.dart';
import 'package:pfe_app/screens/userScreens/sorties.dart';
import 'package:pfe_app/screens/userScreens/sites.dart';

class Navigation extends StatefulWidget {
  const Navigation({super.key});

  @override
  State<Navigation> createState() => _NavigationState();
}

class _NavigationState extends State<Navigation> {
  int _selectedIndex = 0;

  // Liste des pages
  final List<Widget> _pages = [
    const HomeTab(),
    const Sites(),
    const Sorties(),
    const Messages(),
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
          Icon(Icons.home, size: 30, color: Colors.white),
          Icon(Icons.location_on, size: 30, color: Colors.white),
          Icon(Icons.calendar_today, size: 30, color: Colors.white),
          Icon(Icons.message, size: 30, color: Colors.white),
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