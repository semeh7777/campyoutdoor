import 'package:flutter/material.dart';
import 'package:pfe_app/screens/userScreens/explore_page.dart';
import 'package:pfe_app/screens/userScreens/sites.dart';
import 'package:pfe_app/screens/userScreens/sorties.dart';
import 'package:pfe_app/screens/userScreens/messages.dart';
import 'package:pfe_app/screens/userScreens/create_outing_page.dart';
import 'package:pfe_app/screens/userScreens/ai_chat_page.dart';
import 'package:pfe_app/screens/userScreens/materiels_list_screen.dart';
import 'package:pfe_app/services/api_service.dart';
import 'dart:convert';
import 'package:pfe_app/services/auth_service.dart';
import 'package:pfe_app/screens/profile/profile.dart'; // Pour themeModeNotifier
import 'package:pfe_app/widgets/ai_chat_bubble.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return const HomeTab();
  }
}

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> with TickerProviderStateMixin {
  late AnimationController _bannerController;
  late AnimationController _cardsController;
  late Animation<double> _bannerAnimation;
  late Animation<double> _cardsAnimation;
  String userName = '';
  List<CampingSite> _popularSites = [];
  List<Sortie> _popularSorties = [];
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
      final sortiesRes = await ApiService.get('/sorties');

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

          if (sortiesRes.statusCode == 200) {
            final List<dynamic> sortiesData = jsonDecode(sortiesRes.body);
            _popularSorties = sortiesData
                .map((json) => Sortie.fromJson(json))
                .toList();
            _popularSorties.sort((a, b) => b.participants.compareTo(a.participants));
            _popularSorties = _popularSorties.take(5).toList();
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
                            const Icon(Icons.wb_sunny_rounded,
                                color: Colors.amber, size: 22),
                            const SizedBox(width: 8),
                            Text(
                              'Campy Outdoor 🏕️',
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
                          'Bienvenue ${userName.isNotEmpty ? userName : ""} ! 👋 Explorez des sites, organisez\ndes sorties et partagez vos aventures.',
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
                  'Actions rapides',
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
                          icon: Icons.map_rounded,
                          title: 'Explorer',
                          gradientColors: const [
                            Color(0xFF00897B),
                            Color(0xFF26C6DA)
                          ],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ExplorerPage()),
                          ),
                        ),
                        _ActionCard(
                          icon: Icons.add_circle_rounded,
                          title: 'Créer une sortie',
                          gradientColors: const [
                            Color(0xFFE65100),
                            Color(0xFFFF8F00)
                          ],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const CreateOutingPage()),
                          ),
                        ),
                        _ActionCard(
                          icon: Icons.outdoor_grill_rounded,
                          title: 'Matériels',
                          gradientColors: const [
                           Color(0xFF6A1B9A),
                           Color(0xFFAB47BC)
                          ],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const MaterielsListScreen()),
                          ),
                        ),
                        _ActionCard(
                          icon: Icons.smart_toy_rounded,
                          title: 'Assistant IA',
                          gradientColors: const [
                           Color(0xFF1B5E20),
                           Color(0xFF4CAF50)
                          ],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const AiChatPage()),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sites populaires',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).brightness == Brightness.light ? const Color(0xFF1A1A1A) : Colors.white,
                      ),
                    ),
                  ],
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

              const SizedBox(height: 24),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Sorties populaires',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).brightness == Brightness.light ? const Color(0xFF1A1A1A) : Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              _isDataLoading
                  ? const _LoadingPlaceholder()
                  : SizedBox(
                      height: 150,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: _popularSorties.length,
                        itemBuilder: (context, index) => _PopularSortieCard(sortie: _popularSorties[index]),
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
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {},
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Stack(
                    children: [
                      Container(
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
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.black54,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 12),
                              const SizedBox(width: 4),
                              Text(
                                '${site.rating}',
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.place, size: 10, color: Colors.grey),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              site.location,
                              style: const TextStyle(color: Colors.grey, fontSize: 10),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PopularSortieCard extends StatelessWidget {
  final Sortie sortie;
  const _PopularSortieCard({required this.sortie});

  @override
  Widget build(BuildContext context) {
    final hasImages = sortie.images.isNotEmpty;
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 16, bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border(left: BorderSide(color: sortie.color, width: 4)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
               // Detail page navigation could be added here if needed, 
               // but HomeScreen logic usually handles it via a separate navigator or by passing context.
               // For now let's just make it look good.
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasImages)
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      width: double.infinity,
                      child: Image.network(
                        sortie.normalizeUrl(sortie.images[0]),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          color: sortie.color.withOpacity(0.1),
                          child: Icon(sortie.icon, color: sortie.color, size: 24),
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    flex: 1,
                    child: Container(
                      width: double.infinity,
                      color: sortie.color.withOpacity(0.1),
                      child: Icon(sortie.icon, color: sortie.color, size: 24),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(sortie.icon, size: 14, color: sortie.color),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              sortie.title,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Par ${sortie.organizer}',
                        style: const TextStyle(color: Colors.grey, fontSize: 9),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.calendar_today, size: 10, color: Colors.green[700]),
                          const SizedBox(width: 4),
                          Text(sortie.date, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500)),
                          const Spacer(),
                          Text(
                            '${sortie.participants} pers.',
                            style: TextStyle(color: Colors.green[800], fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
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
