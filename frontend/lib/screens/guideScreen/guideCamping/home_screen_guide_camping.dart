import 'package:flutter/material.dart';
import 'package:pfe_app/screens/userScreens/materiels_list_screen.dart';
import 'package:pfe_app/screens/userScreens/messages.dart';
import 'package:pfe_app/services/api_service.dart';
import 'dart:convert';
import 'package:pfe_app/services/auth_service.dart';
import 'package:pfe_app/screens/guideScreen/guideCamping/reservations_list_screen.dart';
import 'package:pfe_app/screens/profile/profile.dart'; // For themeModeNotifier
import 'package:pfe_app/screens/userScreens/sites.dart'; // For CampingSite
import 'package:pfe_app/screens/guideScreen/guideCamping/materiels_guide_screen.dart';

import 'package:pfe_app/widgets/ai_chat_bubble.dart';

class HomeScreenGuideCamping extends StatefulWidget {
  const HomeScreenGuideCamping({super.key});

  @override
  State<HomeScreenGuideCamping> createState() => _HomeScreenGuideCampingState();
}

class _HomeScreenGuideCampingState extends State<HomeScreenGuideCamping> {
  @override
  Widget build(BuildContext context) {
    return const HomeTabGuideCamping();
  }
}

class HomeTabGuideCamping extends StatefulWidget {
  const HomeTabGuideCamping({super.key});

  @override
  State<HomeTabGuideCamping> createState() => _HomeTabGuideCampingState();
}

class _HomeTabGuideCampingState extends State<HomeTabGuideCamping> with TickerProviderStateMixin {
  late AnimationController _bannerController;
  late AnimationController _cardsController;
  late Animation<double> _bannerAnimation;
  late Animation<double> _cardsAnimation;
  String userName = '';
  List<CampingSite> _popularSites = [];
  bool _isDataLoading = true;

  Future<void> _loadUser() async {
    final user = await AuthService.getCurrentUser();
    if (mounted) {
      setState(() {
        userName = user['name'] ?? '';
      });
    }
  }

  Future<void> _fetchData() async {
    if (!mounted) return;
    setState(() => _isDataLoading = true);
    
    try {
      final sitesRes = await ApiService.get('/sites');

      if (mounted) {
        setState(() {
          if (sitesRes.statusCode == 200) {
            final List<dynamic> sitesData = jsonDecode(sitesRes.body);
            _popularSites = sitesData
                .map((json) => CampingSite.fromJson(json))
                .toList();
            _popularSites.sort((a, b) => b.rating.compareTo(a.rating));
            _popularSites = _popularSites.take(5).toList();
          }
          _isDataLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching home data: $e');
      if (mounted) setState(() => _isDataLoading = false);
    }
  }

  @override
  void initState() {
    super.initState();
    _loadUser();
    _fetchData();
    _bannerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _cardsController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _bannerAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _bannerController, curve: Curves.easeOut),
    );
    _cardsAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _cardsController, curve: Curves.easeOutCubic),
    );

    _bannerController.forward();
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _cardsController.forward();
    });
  }

  @override
  void dispose() {
    _bannerController.dispose();
    _cardsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bannerSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _bannerController, curve: Curves.easeOut),
    );

    final cardsSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _cardsController, curve: Curves.easeOutCubic),
    );

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: Theme.of(context).brightness == Brightness.light
                ? [
                    const Color.fromARGB(255, 168, 215, 172),
                    const Color.fromARGB(255, 255, 255, 255),
                  ]
                : [const Color(0xFF1B5E20), const Color(0xFF121212)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              FadeTransition(
                opacity: _bannerAnimation,
                child: SlideTransition(
                  position: bannerSlideAnimation,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF1B5E20),
                          Color(0xFF2E7D32),
                          Color(0xFF43A047)
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(36),
                        bottomRight: Radius.circular(36),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.terrain_rounded,
                                color: Colors.amber, size: 22),
                            const SizedBox(width: 8),
                            Text(
                              'Guide Camping 🏕️',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    color: const Color.fromARGB(
                                        255, 232, 226, 226),
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                            ),
                            const Spacer(),
                            ValueListenableBuilder<ThemeMode>(
                              valueListenable: themeModeNotifier,
                              builder: (context, mode, _) {
                                return IconButton(
                                  icon: Icon(
                                    mode == ThemeMode.dark
                                        ? Icons.light_mode_rounded
                                        : Icons.dark_mode_rounded,
                                    color: Colors.white,
                                  ),
                                  onPressed: () {
                                    themeModeNotifier.value =
                                        mode == ThemeMode.dark
                                            ? ThemeMode.light
                                            : ThemeMode.dark;
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Bienvenue Guide ${userName.isNotEmpty ? userName : ""} ! 👋 Gérez votre site et accompagnez les campeurs.',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 14),
                child: Text(
                  'Gestion Camping',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).brightness == Brightness.light ? const Color(0xFF1A1A1A) : Colors.white,
                  ),
                ),
              ),

              FadeTransition(
                opacity: _cardsAnimation,
                child: SlideTransition(
                  position: cardsSlideAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.8,
                      children: [
                        _ActionCard(
                          icon: Icons.store_rounded,
                          title: 'Mon Site',
                          gradientColors: const [
                            Color(0xFF00897B),
                            Color(0xFF26C6DA)
                          ],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const Sites(
                                  onlyAssigned: true,
                                  canGoBack: true,
                                ),
                              ),
                            );
                          },
                        ),
                        _ActionCard(
                          icon: Icons.people_rounded,
                          title: 'Réservations',
                          gradientColors: const [
                            Color(0xFFF57C00),
                            Color(0xFFFFB74D)
                          ],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ReservationsListScreen(),
                              ),
                            );
                          },
                        ),
                        _ActionCard(
                          icon: Icons.chat_rounded,
                          title: 'Messages Clients',
                          gradientColors: const [
                            Color(0xFF6A1B9A),
                            Color(0xFFAB47BC)
                          ],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const Messages()),
                          ),
                        ),
                        _ActionCard(
                          icon: Icons.outdoor_grill_rounded,
                          title: 'Matériels',
                          gradientColors: const [
                            Color(0xFFD32F2F),
                            Color(0xFFEF5350)
                          ],
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const MaterielsListScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Text(
                  'Sites populaires',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).brightness == Brightness.light ? const Color(0xFF1A1A1A) : Colors.white,
                  ),
                ),
              ),
              _isDataLoading
                  ? const _LoadingPlaceholder()
                  : SizedBox(
                      height: 180,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _popularSites.length,
                        itemBuilder: (context, index) => _PopularSiteCard(site: _popularSites[index]),
                      ),
                    ),
              const SizedBox(height: 30),
             ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PopularSiteCard extends StatelessWidget {
  final CampingSite site;
  const _PopularSiteCard({required this.site});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      margin: const EdgeInsets.only(right: 16, bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: site.iconColor.withOpacity(0.1),
                child: site.images.isNotEmpty
                    ? Image.network(
                        site.getFirstImageUrl(),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Icon(site.icon, color: site.iconColor, size: 40),
                      )
                    : Icon(site.icon, color: site.iconColor, size: 40),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    site.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingPlaceholder extends StatelessWidget {
  const _LoadingPlaceholder();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: 3,
        itemBuilder: (_, __) => Container(
          width: 180,
          margin: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final List<Color> gradientColors;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.onTap,
    required this.gradientColors,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: gradientColors.last.withOpacity(0.45),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 30, color: Colors.white),
              const SizedBox(height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
