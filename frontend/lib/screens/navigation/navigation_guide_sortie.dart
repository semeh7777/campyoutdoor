import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:pfe_app/screens/guideScreen/guideSortie/home_screen_guide_sortie.dart';
import 'package:pfe_app/screens/guideScreen/guideSortie/participants_list_screen.dart';
import 'package:pfe_app/screens/profile/profile.dart';
import 'package:pfe_app/screens/userScreens/sorties.dart';
import 'package:pfe_app/widgets/ai_chat_bubble.dart';

class NavigationGuideSortie extends StatefulWidget {
  const NavigationGuideSortie({super.key});

  @override
  State<NavigationGuideSortie> createState() => _NavigationGuideSortieState();
}

class _NavigationGuideSortieState extends State<NavigationGuideSortie> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [ // Liste des pages pour le guide de sortie
    const HomeTabGuideSortie(),
    const Sorties(onlyAssigned: false), //onlyAssigned false ya3ni les sorties lkol
    const Sorties(onlyAssigned: true), // onlyAssigned true ya3ni les sorties li lguide m3ayen fihom
    const ParticipantsListScreen(),
    const Profile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, //bech ykoun lbody warra navigation bar
      floatingActionButton: const AiChatBubble(),
      body: _pages[_selectedIndex],
      bottomNavigationBar: CurvedNavigationBar(
        index: _selectedIndex, //index mta3 page li a7na fiha taw
        height: 60.0,
        items: const <Widget>[ //icons mta3 navigation bar
          Icon(Icons.home, size: 30, color: Colors.white),
          Icon(Icons.explore_rounded, size: 30, color: Colors.white), // All outings
          Icon(Icons.hiking_rounded, size: 30, color: Colors.white), // My assigned outing
          Icon(Icons.people_alt_rounded, size: 30, color: Colors.white),
          Icon(Icons.person, size: 30, color: Colors.white),
        ],
        color: const Color.fromARGB(255, 15, 46, 9),
        buttonBackgroundColor: const Color.fromARGB(255, 22, 101, 20),
        backgroundColor: const Color.fromARGB(0, 240, 0, 0),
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
