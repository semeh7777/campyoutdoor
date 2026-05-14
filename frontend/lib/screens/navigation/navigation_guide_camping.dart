import 'package:flutter/material.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:pfe_app/screens/guideScreen/guideCamping/home_screen_guide_camping.dart';
import 'package:pfe_app/screens/guideScreen/guideCamping/reservations_list_screen.dart';
import 'package:pfe_app/screens/profile/profile.dart';
import 'package:pfe_app/screens/userScreens/sites.dart';
import 'package:pfe_app/screens/userScreens/experiences_feed.dart';
import 'package:pfe_app/widgets/ai_chat_bubble.dart';

class NavigationGuideCamping extends StatefulWidget {
  const NavigationGuideCamping({super.key});

  @override
  State<NavigationGuideCamping> createState() => _NavigationGuideCampingState();
}

class _NavigationGuideCampingState extends State<NavigationGuideCamping> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const HomeTabGuideCamping(),
    const Sites(onlyAssigned: false),
    const Sites(onlyAssigned: true),
    const ReservationsListScreen(),
    const ExperiencesFeedScreen(),
    const Profile(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      floatingActionButton: const AiChatBubble(),
      body: _pages[_selectedIndex],
      bottomNavigationBar: CurvedNavigationBar(
        index: _selectedIndex,
        height: 60.0,
        items: const <Widget>[
          Icon(Icons.home, size: 30, color: Colors.white),
          Icon(Icons.explore_rounded, size: 30, color: Colors.white),
          Icon(Icons.store_rounded, size: 30, color: Colors.white),
          Icon(Icons.people_alt_rounded, size: 30, color: Colors.white),
          Icon(Icons.landscape_rounded, size: 30, color: Colors.white),
          Icon(Icons.person, size: 30, color: Colors.white),
        ],
        color: const Color.fromARGB(255, 15, 46, 9),
        buttonBackgroundColor: const Color.fromARGB(255, 22, 101, 20),
        backgroundColor: Colors.transparent,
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
