import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:pfe_app/screens/login_screen.dart';
// import 'package:pfe_app/screens/login_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingPageData> _pages = const [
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
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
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
              _buildHeader(),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (context, index) => _buildPage(_pages[index], index),
                ),
              ),
              _buildCenteredFooter(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => _pageController.jumpToPage(_pages.length - 1),
            child: const Text(
              "Passer",
              style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage(_OnboardingPageData page, int index) {
    final isCurrent = _currentPage == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: Icon(page.icon, size: 100, color: Colors.white),
          )
          .animate(target: isCurrent ? 1 : 0)
          .fade(duration: 600.ms)
          .scale(delay: 200.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 60),
          Text(
            page.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
          ).animate(target: isCurrent ? 1 : 0).fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),
          const SizedBox(height: 20),
          Text(
            page.description,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.8), height: 1.5),
          ).animate(target: isCurrent ? 1 : 0).fadeIn(delay: 600.ms).slideY(begin: 0.2, end: 0),
        ],
      ),
    );
  }

  Widget _buildCenteredFooter() {
    bool isLast = _currentPage == _pages.length - 1;
    bool isFirst = _currentPage == 0;

    // Style commun pour les deux boutons
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: const Color(0xFF1B5E20),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
      elevation: 2,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // BOUTON PRÉCÉDENT
          Align(
            alignment: Alignment.centerLeft,
            child: Opacity(
              opacity: isFirst ? 0.0 : 1.0,
              child: ElevatedButton(
                onPressed: isFirst ? null : () => _pageController.previousPage(duration: 400.ms, curve: Curves.easeInOut),
                style: buttonStyle,
                child: const Text("Précédent", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ),

          // INDICATEURS CENTRÉS
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              _pages.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 8,
                width: _currentPage == index ? 24 : 8,
                decoration: BoxDecoration(
                  color: _currentPage == index ? Colors.white : Colors.white24,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),

          // BOUTON SUIVANT
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton(
              onPressed: () {
                if (isLast) {
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const Login()));
                } else {
                  _pageController.nextPage(duration: 400.ms, curve: Curves.easeInOut);
                }
              },
              style: buttonStyle,
              child: AnimatedSwitcher(
                duration: 300.ms,
                child: Text(
                  isLast ? "Log In" : "Suivant",
                  key: ValueKey(isLast),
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

class _OnboardingPageData {
  final String title;
  final String description;
  final IconData icon;
  const _OnboardingPageData({required this.title, required this.description, required this.icon});
}