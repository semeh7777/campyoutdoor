import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:pfe_app/screens/guideScreen/guideSortie/home_screen_guide_sortie.dart';
import 'package:pfe_app/screens/guideScreen/guideSortie/participants_list_screen.dart';
import 'package:pfe_app/screens/profile/profile.dart';
import 'package:pfe_app/screens/userScreens/sorties.dart';
import 'package:pfe_app/screens/userScreens/experiences_feed.dart';
import 'package:pfe_app/widgets/ai_chat_bubble.dart';

class NavigationGuideSortie extends StatefulWidget {
  const NavigationGuideSortie({super.key});

  @override
  State<NavigationGuideSortie> createState() => _NavigationGuideSortieState();
}

class _NavigationGuideSortieState extends State<NavigationGuideSortie> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomeTabGuideSortie(),
    const Sorties(onlyAssigned: false),
    const Sorties(onlyAssigned: true),
    const ParticipantsListScreen(),
    const ExperiencesFeedScreen(),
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
        items: const <Widget>[
          Icon(Icons.home, size: 30, color: Colors.white),
          Icon(Icons.explore_rounded, size: 30, color: Colors.white),
          Icon(Icons.hiking_rounded, size: 30, color: Colors.white),
          Icon(Icons.people_alt_rounded, size: 30, color: Colors.white),
          Icon(Icons.landscape_rounded, size: 30, color: Colors.white),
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
