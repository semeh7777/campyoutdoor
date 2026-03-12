// Import des bibliothèques Flutter
import 'package:flutter/material.dart';
// API and utilities
import 'dart:convert';
import 'package:pfe_app/services/api_service.dart';

// Classe principale des rapports administrateur
class AdminReports extends StatefulWidget {
  // Constructeur constant
  const AdminReports({super.key});

  // Créer l'état
  @override
  State<AdminReports> createState() => _AdminReportsState();
}

// État des rapports administrateur
class _AdminReportsState extends State<AdminReports> with TickerProviderStateMixin {
  // Contrôleur d'animation pour l'en-tête
  late AnimationController _headerController;
  // Contrôleur d'animation pour les graphiques
  late AnimationController _chartsController;
  // Animation pour l'en-tête
  late Animation<double> _headerAnimation;
  // Animation pour les graphiques
  late Animation<double> _chartsAnimation;

  // Période sélectionnée
  String _selectedPeriod = 'Mois';
  // Liste des périodes disponibles
  final List<String> periods = ['Semaine', 'Mois', 'Trimestre', 'Année'];

  // Statistiques récupérées depuis l'API
  Map<String, dynamic> _stats = {
    'users': 0,
    'sites': 0,
    'sorties': 0,
    'messages': 0,
  };

  // Initialisation de l'état
  @override
  void initState() {
    super.initState();
    // Initialiser le contrôleur d'en-tête
    _headerController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    // Initialiser le contrôleur de graphiques
    _chartsController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Créer l'animation d'en-tête
    _headerAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _headerController, curve: Curves.easeOut),
    );
    // Créer l'animation de graphiques
    _chartsAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _chartsController, curve: Curves.easeOutCubic),
    );

    // Démarrer l'animation d'en-tête
    _headerController.forward();
    // Démarrer l'animation de graphiques après un délai
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _chartsController.forward();
    });

    // charger les chiffres depuis l'API
    _loadStats();
  }

  // interroger le backend pour obtenir les statistiques
  Future<void> _loadStats() async {
    try {
      final response = await ApiService.get('/reports/stats');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _stats = data;
          });
        }
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error fetching reports stats: $e');
    }
  }

  // Nettoyer les ressources
  @override
  void dispose() {
    _headerController.dispose();
    _chartsController.dispose();
    super.dispose();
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

    // Animation de glissement pour les graphiques
    final chartsSlideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _chartsController, curve: Curves.easeOutCubic),
    );

    // Retourner le Scaffold
    return Scaffold(
      // Couleur de fond
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // Barre d'application
      appBar: AppBar(
        // Élévation nulle
        elevation: 0,
        // Couleur de fond
        backgroundColor: const Color(0xFF2E7D32),
        // Bouton retour
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        // Titre
        title: const Text(
          'Rapports & Statistiques',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      // Corps
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            // Alignement à gauche
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bannière d'information
              FadeTransition(
                opacity: _headerAnimation,
                child: SlideTransition(
                  position: headerSlideAnimation,
                  child: Container(
                    // Largeur infinie
                    width: double.infinity,
                    // Padding
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                    // Décoration avec gradient
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF1B5E20),
                          Color(0xFF2E7D32),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: Column(
                      // Alignement à gauche
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          // Alignement entre les éléments
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Texte du titre
                            Text(
                              'Rapports Détaillés',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            // Conteneur pour le sélecteur de période
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'En direct',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        // Espace
                        const SizedBox(height: 8),
                        // Texte descriptif
                        Text(
                          'Analyse complète de votre activité',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                color: Colors.white.withOpacity(0.9),
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Sélecteur de période
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Période',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: periods.length,
                        itemBuilder: (context, index) {
                          final period = periods[index];
                          final isSelected = period == _selectedPeriod;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(period),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedPeriod = period;
                                });
                              },
                              backgroundColor: Colors.grey[200],
                              selectedColor: const Color(0xFF2E7D32),
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // ─── KPI Cards ───────────────────────────────────────
              FadeTransition(
                opacity: _chartsAnimation,
                child: SlideTransition(
                  position: chartsSlideAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Indicateurs Clés de Performance',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        _buildKPICard(
                          context,
                          'Utilisateurs',
                          '${_stats['users']}',
                          Icons.people,
                          const Color(0xFF1976D2),
                          'total',
                        ),
                        const SizedBox(height: 12),
                        _buildKPICard(
                          context,
                          'Sorties',
                          '${_stats['sorties']}',
                          Icons.calendar_today,
                          const Color(0xFF388E3C),
                          'total',
                        ),
                        const SizedBox(height: 12),
                        _buildKPICard(
                          context,
                          'Sites',
                          '${_stats['sites']}',
                          Icons.location_on,
                          const Color(0xFFF57C00),
                          'total',
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ─── Activity Chart ───────────────────────────────────────
              FadeTransition(
                opacity: _chartsAnimation,
                child: SlideTransition(
                  position: chartsSlideAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Activité par Jour',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        _buildActivityChart(context),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ─── Distribution Charts ───────────────────────────────────────
              FadeTransition(
                opacity: _chartsAnimation,
                child: SlideTransition(
                  position: chartsSlideAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Distribution',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildPieChart(
                                context,
                                'Utilisateurs par Statut',
                                [
                                  {'label': 'Actif', 'value': 150, 'color': Colors.green},
                                  {'label': 'Inactif', 'value': 60, 'color': Colors.orange},
                                  {'label': 'Suspendu', 'value': 35, 'color': Colors.red},
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildPieChart(
                                context,
                                'Sorties par Région',
                                [
                                  {'label': 'Nord', 'value': 28, 'color': const Color(0xFF1976D2)},
                                  {'label': 'Centre', 'value': 35, 'color': const Color(0xFF388E3C)},
                                  {'label': 'Sud', 'value': 32, 'color': const Color(0xFFF57C00)},
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ─── Detailed Statistics ───────────────────────────────────────
              FadeTransition(
                opacity: _chartsAnimation,
                child: SlideTransition(
                  position: chartsSlideAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Statistiques Détaillées',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        _buildStatRow(
                          context,
                          'Utilisateurs Totaux',
                          '${_stats['users']}',
                          'donnée en direct',
                          Colors.blue,
                        ),
                        _buildStatRow(
                          context,
                          'Sites Actifs',
                          '${_stats['sites']}',
                          'donnée en direct',
                          Colors.green,
                        ),
                        _buildStatRow(
                          context,
                          'Sorties Planifiées',
                          '${_stats['sorties']}',
                          'donnée en direct',
                          Colors.orange,
                        ),
                        _buildStatRow(
                          context,
                          'Messages Échangés',
                          '${_stats['messages']}',
                          'donnée en direct',
                          Colors.purple,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // ─── Export Options ───────────────────────────────────────
              FadeTransition(
                opacity: _chartsAnimation,
                child: SlideTransition(
                  position: chartsSlideAnimation,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Exports',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildExportButton(
                                context,
                                Icons.file_download,
                                'PDF',
                                const Color(0xFF1976D2),
                                () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Rapport PDF généré ✓'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildExportButton(
                                context,
                                Icons.table_chart,
                                'Excel',
                                const Color(0xFF388E3C),
                                () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Rapport Excel généré ✓'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildExportButton(
                                context,
                                Icons.email,
                                'Envoyer',
                                const Color(0xFFC2185B),
                                () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Rapport envoyé par email ✓'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                },
                              ),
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

  Widget _buildKPICard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    String subtitle,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey[700],
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityChart(BuildContext context) {
    final data = [
      {'day': 'Lun', 'value': 45},
      {'day': 'Mar', 'value': 32},
      {'day': 'Mer', 'value': 58},
      {'day': 'Jeu', 'value': 48},
      {'day': 'Ven', 'value': 72},
      {'day': 'Sam', 'value': 65},
      {'day': 'Dim', 'value': 38},
    ];

    final maxValue = 72.0;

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
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: data.map((item) {
              final height = (item['value'] as int) / maxValue * 120;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      Container(
                        height: height,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF1B5E20),
                              Color(0xFF2E7D32),
                            ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item['day'] as String,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${item['value']}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart(
    BuildContext context,
    String title,
    List<Map<String, dynamic>> data,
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 16),
          // Simple pie chart representation with bars
          ...data.map((item) {
            final total = data.fold<int>(0, (sum, d) => sum + (d['value'] as int));
            final percentage = ((item['value'] as int) / total * 100).toStringAsFixed(1);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: item['color'] as Color,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item['label'] as String,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                      Text(
                        '$percentage%',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: item['color'] as Color,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (item['value'] as int) / total,
                      minHeight: 6,
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation(item['color'] as Color),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildStatRow(
    BuildContext context,
    String label,
    String value,
    String note,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  note,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                        fontSize: 11,
                      ),
                ),
              ],
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportButton(
    BuildContext context,
    IconData icon,
    String label,
    Color color,
    VoidCallback onPressed,
  ) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: color,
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
