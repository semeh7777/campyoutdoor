// Import des bibliothèques Flutter
import 'package:flutter/material.dart';
// Import des écrans d'administration
import 'package:pfe_app/screens/adminScreens/admin_outings.dart';
import 'package:pfe_app/screens/adminScreens/admin_sites.dart';
import 'package:pfe_app/screens/adminScreens/admin_users.dart';
import 'package:pfe_app/screens/adminScreens/admin_reports.dart';
// Import du service API
import 'package:pfe_app/services/api_service.dart';
// Import du thème notifier
import 'package:pfe_app/main.dart';
// Import pour les préférences partagées
import 'package:shared_preferences/shared_preferences.dart';
// Import pour le JSON
import 'dart:convert';

// Classe principale du tableau de bord administrateur
class AdminDashboard extends StatefulWidget {
  // Constructeur constant
  const AdminDashboard({super.key});

  // Créer l'état
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

// État du tableau de bord administrateur
class _AdminDashboardState extends State<AdminDashboard>
    with TickerProviderStateMixin {
  // Contrôleur d'animation pour l'en-tête
  late AnimationController _headerController;
  // Contrôleur d'animation pour les cartes
  late AnimationController _cardsController;
  // Animation pour l'en-tête
  late Animation<double> _headerAnimation;
  // Animation pour les cartes
  late Animation<double> _cardsAnimation;

  // Initialisation de l'état
  @override
  void initState() {
    super.initState();
    // Initialiser le contrôleur d'en-tête
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    // Initialiser le contrôleur de cartes
    _cardsController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Créer l'animation d'en-tête
    _headerAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOut),
    );
    // Créer l'animation de cartes
    _cardsAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _cardsController, curve: Curves.easeOutCubic),
    );

    // Démarrer l'animation d'en-tête
    _headerController.forward();
    // Démarrer l'animation de cartes après un délai
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _cardsController.forward();
    });
  }

  // Nettoyer les ressources
  // Nettoyer les ressources
  @override
  void dispose() {
    _headerController.dispose();
    _cardsController.dispose();
    super.dispose();
  }

  // Méthode pour récupérer les statistiques
  Future<Map<String, dynamic>> _fetchStats() async {
    // Essayer de récupérer les données
    try {
      final response = await ApiService.get('/reports/stats');
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
    } catch (e) {
      print('Error fetching stats: $e');
    }
    // Retourner des valeurs par défaut en cas d'erreur
    return {'users': 0, 'sites': 0, 'sorties': 0, 'messages': 0};
  }

  // Construire l'interface utilisateur
  @override
  Widget build(BuildContext context) {
    // Animation de glissement pour l'en-tête
    final headerSlideAnimation = Tween<Offset>(
      begin: const Offset(0, -0.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOut),
    );

    // Animation de glissement pour les cartes
    final cardsSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _cardsController, curve: Curves.easeOutCubic),
    );

    // Retourner le Scaffold
    return Scaffold(
      // Couleur de fond
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // Corps avec zone sûre
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            // Alignement à gauche
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bannière d'administration
              FadeTransition(
                opacity: _headerAnimation,
                child: SlideTransition(
                  position: headerSlideAnimation,
                  child: Container(
                    // Largeur infinie
                    width: double.infinity,
                    // Padding
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
                    // Décoration avec gradient
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF1B5E20),
                          Color(0xFF2E7D32),
                          Color(0xFF43A047),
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
                      // Alignement à gauche
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                // Icône d'administration
                                const Icon(Icons.admin_panel_settings_rounded,
                                    color: Colors.amber, size: 22),
                                // Espace
                                const SizedBox(width: 8),
                                // Texte du titre
                                Text(
                                  'Centre d\'Administration',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(
                                        color: const Color.fromARGB(
                                            255, 232, 226, 226),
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
                        const SizedBox(height: 16),
                        Text(
                          'Bienvenue dans l\'espace administration 🔐',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ─── Statistics Section ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FadeTransition(
                  opacity: _cardsAnimation,
                  child: SlideTransition(
                    position: cardsSlideAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Statistiques Principales',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 16),
                        FutureBuilder<Map<String, dynamic>>(
                          future: _fetchStats(),
                          builder: (context, snapshot) {
                            final stats = snapshot.data ?? {'users': '-', 'sites': '-', 'sorties': '-', 'messages': '-'};
                            return GridView.count(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              children: [
                                _buildStatCard(
                                  context,
                                  'Utilisateurs',
                                  '${stats['users']}',
                                  Icons.people,
                                  const Color(0xFF1976D2),
                                ),
                                _buildStatCard(
                                  context,
                                  'Sites',
                                  '${stats['sites']}',
                                  Icons.location_on,
                                  const Color(0xFF388E3C),
                                ),
                                _buildStatCard(
                                  context,
                                  'Sorties',
                                  '${stats['sorties']}',
                                  Icons.calendar_today,
                                  const Color(0xFFF57C00),
                                ),
                                _buildStatCard(
                                  context,
                                  'Messages',
                                  '${stats['messages']}',
                                  Icons.message,
                                  const Color(0xFFC2185B),
                                ),
                              ],
                            );
                          }
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // ─── Admin Actions ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FadeTransition(
                  opacity: _cardsAnimation,
                  child: SlideTransition(
                    position: cardsSlideAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Gestion',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 16),
                        _buildAdminMenuCard(context, [
                          _buildAdminMenuItem(
                            context,
                            Icons.people_rounded,
                            'Gérer les Utilisateurs',
                            'Ajouter, modifier, supprimer des utilisateurs',
                            Colors.blue,
                            () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminUsers(),
                                  ),
                                )
                          ),
                          const Divider(),
                          _buildAdminMenuItem(
                            context,
                            Icons.location_on_rounded,
                            'Gérer les Sites',
                            'Ajouter et modifier les sites de camping',
                            Colors.green,
                            () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminSites(),
                                  ),
                                ),
                          ),
                          const Divider(),
                          _buildAdminMenuItem(
                            context,
                            Icons.calendar_today_rounded,
                            'Gérer les Sorties',
                            'Ajouter et modifier les sorties',
                            Colors.orange,
                            () =>
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminOutings(),
                                  ),
                                ),
                          ),
                          const Divider(),
                          _buildAdminMenuItem(
                            context,
                            Icons.assessment_rounded,
                            'Rapports & Statistiques',
                            'Voir les rapports détaillés',
                            Colors.purple,
                            () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminReports(),
                                  ),
                                ),
                          ),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // ─── Quick Actions ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FadeTransition(
                  opacity: _cardsAnimation,
                  child: SlideTransition(
                    position: cardsSlideAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Actions Rapides',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildQuickActionButton(
                              context,
                              Icons.add_circle_outline,
                              'Nouvel Utilisateur',
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminUsers(),
                                  ),
                                );
                              },
                            ),
                            _buildQuickActionButton(
                              context,
                              Icons.add_location,
                              'Nouveau Site',
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminSites(),
                                  ),
                                );
                              },
                            ),
                            _buildQuickActionButton(
                              context,
                              Icons.event_note,
                              'Nouvelle Sortie',
                              () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminOutings(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminMenuCard(
    BuildContext context,
    List<Widget> children,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: children,
        ),
      ),
    );
  }

  Widget _buildAdminMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      splashColor: color.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: color.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      splashColor: const Color(0xFF2E7D32).withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF2E7D32).withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: const Color(0xFF2E7D32),
                size: 24,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    fontSize: 11,
                  ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
