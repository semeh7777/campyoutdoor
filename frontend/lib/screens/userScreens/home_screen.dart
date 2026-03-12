import 'package:flutter/material.dart';
import 'package:pfe_app/screens/userScreens/explore_page.dart';
import 'package:pfe_app/screens/userScreens/sorties.dart';
import 'package:pfe_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

  void _openInfoPage({
    required IconData icon,
    required String title,
    required String subtitle,
    required String details,
    String? primaryActionLabel,
    IconData? primaryActionIcon,
    WidgetBuilder? primaryActionBuilder,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _InfoDetailsPage(
          icon: icon,
          title: title,
          subtitle: subtitle,
          details: details,
          primaryActionLabel: primaryActionLabel,
          primaryActionIcon: primaryActionIcon,
          primaryActionBuilder: primaryActionBuilder,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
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
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Hero Banner animé ───────────────────────────────────────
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                              ],
                            ),
                            IconButton(
                              icon: Icon(
                                themeNotifier.value == ThemeMode.dark
                                    ? Icons.light_mode_rounded
                                    : Icons.dark_mode_rounded,
                                color: Colors.white70,
                                size: 24,
                              ),
                              onPressed: () async {
                                final isDark = themeNotifier.value == ThemeMode.dark;
                                themeNotifier.value = isDark ? ThemeMode.light : ThemeMode.dark;
                                final prefs = await SharedPreferences.getInstance();
                                await prefs.setBool('darkMode', !isDark);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Bienvenue ! 👋 Explorez des sites, organisez\ndes sorties et partagez vos aventures.',
                          style: TextStyle(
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

              // ─── Section title ─────────────────────────────────────────
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 28, 20, 14),
                child: Text(
                  'Actions rapides',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ),

              // ─── Action cards grid animées ───────────────────────────────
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
                          icon: Icons.event_rounded,
                          title: 'Mes sorties',
                          gradientColors: const [
                            Color(0xFF283593),
                            Color(0xFF5C6BC0)
                          ],
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const Sorties()),
                          ),
                        ),
                        _ActionCard(
                          icon: Icons.smart_toy_rounded,
                          title: 'Assistant IA',
                          gradientColors: const [
                            Color(0xFF6A1B9A),
                            Color(0xFFAB47BC)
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
              // ─── Section infos / suggestions ───────────────────────────────
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Text(
                  'Pour vous',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ),
              SizedBox(
                height: 140,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _InfoCardSmall(
                      icon: Icons.terrain_rounded,
                      title: 'Nouveaux spots',
                      subtitle: 'Découvrez des lieux\nà proximité.',
                      onTap: () => _openInfoPage(
                        icon: Icons.terrain_rounded,
                        title: 'Nouveaux spots',
                        subtitle: 'Découvrez des lieux à proximité.',
                        details:
                            'Retrouvez les derniers sites ajoutés autour de vous.\n\n'
                            '• Consultez les photos et l’accès\n'
                            '• Vérifiez les services disponibles\n'
                            '• Enregistrez vos favoris',
                        primaryActionLabel: 'Explorer',
                        primaryActionIcon: Icons.map_rounded,
                        primaryActionBuilder: (_) => const ExplorerPage(),
                      ),
                    ),
                    SizedBox(width: 12),
                    _InfoCardSmall(
                      icon: Icons.star_rounded,
                      title: 'Sorties populaires',
                      subtitle: 'Inspirez-vous des\naventures des autres.',
                      onTap: () => _openInfoPage(
                        icon: Icons.star_rounded,
                        title: 'Sorties populaires',
                        subtitle: 'Inspirez-vous des aventures des autres.',
                        details:
                            'Explorez les sorties les plus appréciées de la communauté.\n\n'
                            '• Voir les itinéraires\n'
                            '• Lire les avis\n'
                            '• Rejoindre ou planifier la vôtre',
                        primaryActionLabel: 'Voir les sorties',
                        primaryActionIcon: Icons.event_rounded,
                        primaryActionBuilder: (_) => const Sorties(),
                      ),
                    ),
                    SizedBox(width: 12),
                    _InfoCardSmall(
                      icon: Icons.lightbulb_rounded,
                      title: 'Conseils camping',
                      subtitle: 'Préparez votre sortie\ncomme un pro.',
                      onTap: () => _openInfoPage(
                        icon: Icons.lightbulb_rounded,
                        title: 'Conseils camping',
                        subtitle: 'Préparez votre sortie comme un pro.',
                        details:
                            'Des recommandations simples pour mieux organiser vos aventures.\n\n'
                            '• Checklist matériel\n'
                            '• Sécurité et météo\n'
                            '• Bonnes pratiques en nature',
                        primaryActionLabel: 'Ouvrir l’assistant IA',
                        primaryActionIcon: Icons.smart_toy_rounded,
                        primaryActionBuilder: (_) => const AiChatPage(),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoDetailsPage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String details;
  final String? primaryActionLabel;
  final IconData? primaryActionIcon;
  final WidgetBuilder? primaryActionBuilder;

  const _InfoDetailsPage({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.details,
    this.primaryActionLabel,
    this.primaryActionIcon,
    this.primaryActionBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final hasPrimaryAction =
        primaryActionBuilder != null && primaryActionLabel != null;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Informations'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        icon,
                        color: const Color(0xFF2E7D32),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF616161),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 14),
                Text(
                  details,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: Color(0xFF424242),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: hasPrimaryAction
                        ? () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: primaryActionBuilder!,
                              ),
                            )
                        : () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2E7D32),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: Icon(
                      hasPrimaryAction
                          ? (primaryActionIcon ?? Icons.arrow_forward_rounded)
                          : Icons.arrow_back_rounded,
                      size: 18,
                    ),
                    label: Text(hasPrimaryAction
                        ? primaryActionLabel!
                        : 'Retour'),
                  ),
                ),
                if (hasPrimaryAction) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2E7D32),
                        side: const BorderSide(color: Color(0xFF2E7D32)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Fermer'),
                    ),
                  ),
                ],
              ],
            ),
          ),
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

class _InfoCardSmall extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _InfoCardSmall({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          width: 190,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF2E7D32),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF616161),
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CampingSitesTab extends StatelessWidget {
  const CampingSitesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sites de Camping'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.pushNamed(context, '/camping-sites'),
          child: const Text('Voir la carte des sites'),
        ),
      ),
    );
  }
}

class OutingsTab extends StatelessWidget {
  const OutingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sorties'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => Navigator.pushNamed(context, '/create-outing'),
          ),
        ],
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.pushNamed(context, '/outings'),
          child: const Text('Voir toutes les sorties'),
        ),
      ),
    );
  }
}

class ChatTab extends StatelessWidget {
  const ChatTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.pushNamed(context, '/chats'),
          child: const Text('Voir les conversations'),
        ),
      ),
    );
  }
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.pushNamed(context, '/profile'),
          child: const Text('Voir le profil'),
        ),
      ),
    );
  }
}
