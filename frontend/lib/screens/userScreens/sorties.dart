import 'package:flutter/material.dart';
import 'package:pfe_app/config/api_config.dart';
import 'package:pfe_app/screens/userScreens/create_outing_page.dart';
import 'package:pfe_app/services/api_service.dart';
import 'package:pfe_app/services/auth_service.dart';
import 'dart:convert';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:pfe_app/screens/userScreens/stripe_payment_page.dart';

// ─────────────────────────────────────────────
//  Data model
// ─────────────────────────────────────────────
enum SortieStatus { upcoming, ongoing, finished, cancelled }

class Sortie {
  final int id;
  final String title;
  final String organizer;
  final String location;
  final String date;
  final String time;
  final int participants;
  final int maxParticipants;
  final SortieStatus status;
  final String description;
  final IconData icon;
  final Color color;
  final int? organizerId;
  final List<String> images;
  final double prix;

  const Sortie({
    required this.id,
    required this.title,
    required this.organizer,
    required this.location,
    required this.date,
    required this.time,
    required this.participants,
    required this.maxParticipants,
    required this.status,
    required this.description,
    required this.icon,
    required this.color,
    this.organizerId,
    this.images = const [],
    this.prix = 0.0,
  });

  factory Sortie.fromJson(Map<String, dynamic> json) {
    SortieStatus status;
    switch (json['status']) {
      case 'upcoming':
        status = SortieStatus.upcoming;
        break;
      case 'ongoing':
        status = SortieStatus.ongoing;
        break;
      case 'finished':
        status = SortieStatus.finished;
        break;
      case 'cancelled':
        status = SortieStatus.cancelled;
        break;
      default:
        status = SortieStatus.upcoming;
    }

    // Map some UI elements based on title keywords
    IconData icon = Icons.terrain;
    Color color = Colors.brown;
    final title = json['titre'].toString().toLowerCase();
    if (title.contains('plage') || title.contains('mer')) {
      icon = Icons.beach_access;
      color = Colors.blue;
    } else if (title.contains('désert') || title.contains('sahara')) {
      icon = Icons.wb_sunny;
      color = Colors.orange;
    } else if (title.contains('forêt') || title.contains('bois')) {
      icon = Icons.forest;
      color = Colors.green;
    } else if (title.contains('randonnée') || title.contains('parc')) {
      icon = Icons.park;
      color = Colors.teal;
    }

    // Parse images
    List<String> images = [];
    if (json['images'] != null) {
      if (json['images'] is String) {
        try {
          final decoded = jsonDecode(json['images']);
          if (decoded is List) {
            images = decoded.map((e) => e.toString()).toList();
          }
        } catch (_) {
          // Fallback
          images = json['images']
              .toString()
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList();
        }
      } else if (json['images'] is List) {
        images = (json['images'] as List).map((e) => e.toString()).toList();
      }
    }

    return Sortie(
      id: json['id'] ?? 0,
      title: json['titre'] ?? 'Sans titre',
      organizer: json['organisateur_nom'] ?? 'Inconnu',
      location: json['localisation'] ?? '',
      date: json['date_sortie'] != null
          ? json['date_sortie'].toString().split('T')[0]
          : 'Date inconnue',
      time: (json['heure'] != null && json['heure'].toString().length >= 5)
          ? json['heure'].toString().substring(0, 5)
          : '--:--',
      participants: int.tryParse(json['participants'].toString()) ?? 0,
      maxParticipants: int.tryParse(json['max_participants'].toString()) ?? 0,
      status: status,
      description: json['description'] ?? '',
      icon: icon,
      color: color,
      organizerId: json['organisateur_id'],
      images: images,
      prix: double.tryParse(json['prix']?.toString() ?? '0.0') ?? 0.0,
    );
  }

  String normalizeUrl(String url) {
    if (url.isEmpty) return '';

    // Clean URL
    String cleanUrl = url.trim().replaceAll('"', '').replaceAll("'", "");
    
    if (cleanUrl.startsWith('http')) {
      // If it's already a full URL, just ensure localhost is replaced for emulator if needed
      if (cleanUrl.contains('localhost') || cleanUrl.contains('127.0.0.1')) {
        return cleanUrl.replaceAll('localhost', '10.0.2.2').replaceAll('127.0.0.1', '10.0.2.2');
      }
      return cleanUrl;
    }

    // Prepend media base URL for relative paths
    final baseUrl = ApiConfig.mediaBaseUrl;
    if (cleanUrl.startsWith('/')) {
      return '$baseUrl$cleanUrl';
    }
    return '$baseUrl/$cleanUrl';
  }
}

// ─────────────────────────────────────────────
//  Main screen
// ─────────────────────────────────────────────
class Sorties extends StatefulWidget {
  final bool canGoBack;
  final bool onlyAssigned;
  const Sorties({super.key, this.canGoBack = false, this.onlyAssigned = false});

  @override
  State<Sorties> createState() => _SortiesState();
}

class _SortiesState extends State<Sorties> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _search = '';
  List<Sortie> _sorties = [];
  bool _isLoading = true;

  static const _tabs = ['Toutes', 'À venir', 'En cours', 'Terminées'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _fetchSorties();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchSorties() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final user = await AuthService.getCurrentUser();
      final assignedId = user['sortie_id'];

      final response = await ApiService.get('/sorties');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _sorties = data.map((json) => Sortie.fromJson(json)).toList();

            if (widget.onlyAssigned) {
              final currentUserName = user['name']?.toLowerCase().trim();
              final currentUserId = user['id'];

              _sorties = _sorties.where((s) {
                final isAssigned =
                    (assignedId != null && s.id.toString() == assignedId);
                final isOrganizerId =
                    (currentUserId != null &&
                    s.organizerId?.toString() == currentUserId);
                final isOrganizerName =
                    (currentUserName != null &&
                    s.organizer.toLowerCase().trim() == currentUserName);

                return isAssigned || isOrganizerId || isOrganizerName;
              }).toList();
            }

            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint('Error fetching sorties: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Sortie> _filtered(List<Sortie> sorties, int tabIndex) {
    final bySearch = sorties.where((s) {
      return s.title.toLowerCase().contains(_search.toLowerCase()) ||
          s.location.toLowerCase().contains(_search.toLowerCase());
    }).toList();

    switch (tabIndex) {
      case 1:
        return bySearch
            .where((s) => s.status == SortieStatus.upcoming)
            .toList();
      case 2:
        return bySearch.where((s) => s.status == SortieStatus.ongoing).toList();
      case 3:
        return bySearch
            .where(
              (s) =>
                  s.status == SortieStatus.finished ||
                  s.status == SortieStatus.cancelled,
            )
            .toList();
      default:
        return bySearch;
    }
  }

  @override
  Widget build(BuildContext context) {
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ──
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (widget.canGoBack)
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    Text(
                      widget.onlyAssigned
                          ? 'Mes Sorties '
                          : 'Toutes les Sorties',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        shadows: [Shadow(blurRadius: 4, color: Colors.black26)],
                      ),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Nouvelle'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.green[700],
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const CreateOutingPage(),
                          ),
                        );
                        if (result == true) {
                          _fetchSorties();
                        }
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  '${_sorties.length} sorties au total',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),

              // ── Search bar ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    onChanged: (v) => setState(() => _search = v),
                    decoration: InputDecoration(
                      hintText: 'Rechercher une sortie...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      prefixIcon: Icon(Icons.search, color: Colors.green[700]),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // ── Tab bar ──
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TabBar(
                  controller: _tabController,
                  onTap: (_) => setState(() {}),
                  indicator: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  labelColor: Colors.green[700],
                  unselectedLabelColor: Colors.white,
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  unselectedLabelStyle: const TextStyle(fontSize: 12),
                  dividerColor: Colors.transparent,
                  tabs: _tabs.map((t) => Tab(text: t)).toList(),
                ),
              ),
              const SizedBox(height: 12),

              // ── List ──
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : TabBarView(
                        controller: _tabController,
                        children: List.generate(
                          _tabs.length,
                          (i) => AnimatedBuilder(
                            animation: _tabController,
                            builder: (context, _) {
                              final items = _filtered(_sorties, i);
                              if (items.isEmpty) {
                                return const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.event_busy,
                                        size: 60,
                                        color: Colors.white54,
                                      ),
                                      SizedBox(height: 12),
                                      Text(
                                        'Aucune sortie trouvée',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }
                              return ListView.builder(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  100,
                                ),
                                itemCount: items.length,
                                itemBuilder: (context, index) => _SortieCard(
                                  sortie: items[index],
                                  onRefresh: _fetchSorties,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OutingsTab extends StatelessWidget {
  const OutingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Sorties(canGoBack: false);
  }
}

// ─────────────────────────────────────────────
//  Sortie Card
// ─────────────────────────────────────────────
class _SortieCard extends StatelessWidget {
  final Sortie sortie;
  final VoidCallback? onRefresh;
  const _SortieCard({required this.sortie, this.onRefresh});

  Color get _statusColor {
    switch (sortie.status) {
      case SortieStatus.upcoming:
        return Colors.blue;
      case SortieStatus.ongoing:
        return Colors.green;
      case SortieStatus.finished:
        return Colors.grey;
      case SortieStatus.cancelled:
        return Colors.red;
    }
  }

  String get _statusLabel {
    switch (sortie.status) {
      case SortieStatus.upcoming:
        return 'À venir';
      case SortieStatus.ongoing:
        return 'En cours';
      case SortieStatus.finished:
        return 'Terminée';
      case SortieStatus.cancelled:
        return 'Annulée';
    }
  }

  @override
  Widget build(BuildContext context) {
    final fillRatio = sortie.participants / sortie.maxParticipants;
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border(left: BorderSide(color: sortie.color, width: 5)),
        boxShadow: [
          BoxShadow(
            color: sortie.color.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => _SortieDetailPage(sortie: sortie),
              ),
            );
            if (result == true && onRefresh != null) {
              onRefresh!();
            }
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image or Icon
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: sortie.color.withOpacity(0.12),
                        ),
                        child: sortie.images.isNotEmpty
                            ? Image.network(
                                sortie.normalizeUrl(sortie.images[0]),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(
                                      sortie.icon,
                                      color: sortie.color,
                                      size: 26,
                                    ),
                              )
                            : Icon(sortie.icon, color: sortie.color, size: 26),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Title + organizer
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sortie.title,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Par ${sortie.organizer}',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Status chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _statusColor.withOpacity(0.4),
                        ),
                      ),
                      child: Text(
                        _statusLabel,
                        style: TextStyle(
                          color: _statusColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Date, time, location
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    _infoChip(Icons.calendar_today, sortie.date),
                    _infoChip(Icons.access_time, sortie.time),
                  ],
                ),
                const SizedBox(height: 6),
                _infoChip(Icons.place, sortie.location),

                const SizedBox(height: 12),

                // Participants progress
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.group, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          '${sortie.participants} / ${sortie.maxParticipants} participants',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${(fillRatio * 100).round()}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: fillRatio >= 1 ? Colors.red : Colors.green[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: fillRatio,
                    minHeight: 6,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      fillRatio >= 1 ? Colors.red : Colors.green[500]!,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: Colors.grey),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}

// ─────────────────────────────────────────────
//  Detail page
// ─────────────────────────────────────────────
class _SortieDetailPage extends StatefulWidget {
  final Sortie sortie;
  const _SortieDetailPage({required this.sortie});

  @override
  State<_SortieDetailPage> createState() => _SortieDetailPageState();
}

class _SortieDetailPageState extends State<_SortieDetailPage> {
  bool _isJoining = false;
  int _currentPage = 1;
  String? _userRole;

  // Mapping des coordonnées réelles pour les lieux connus
  static const Map<String, LatLng> _siteLatLng = {
    'Parc National Ichkeul': LatLng(37.1610, 9.6644),
    'Jebel Zaghouan': LatLng(36.4026, 10.1429),
    'Plage de Sidi Ali El Mekki': LatLng(37.1654, 10.2311),
    'Désert de Douz': LatLng(33.4651, 9.0203),
    'Forêt de Ain Snoussi': LatLng(36.7904, 8.8753),
    'Gorges de Selja': LatLng(34.3333, 8.3500),
    'Cap Serrat': LatLng(37.2185, 9.2105),
    'Beni M\'Tir': LatLng(36.7369, 8.7411),
  };

  LatLng _getLatLng(String location) {
    for (var entry in _siteLatLng.entries) {
      if (location.toLowerCase().contains(entry.key.toLowerCase())) {
        return entry.value;
      }
    }
    // Fallback par défaut vers le centre de la Tunisie
    return const LatLng(33.8869, 9.5375);
  }

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Future<void> _loadUserRole() async {
    final user = await AuthService.getCurrentUser();
    if (mounted) {
      setState(() {
        _userRole = user['role'];
      });
    }
  }

  Future<void> _joinSortie() async {
    setState(() => _isJoining = true);
    try {
      final user = await AuthService.getCurrentUser();
      final userId = user['id'];

      if (userId == null) {
        throw Exception('Veuillez vous reconnecter pour rejoindre une sortie');
      }

      final response =
          await ApiService.post('/payments/create-checkout-session', {
            'type': 'sortie',
            'id': widget.sortie.id,
            'user_id': userId,
            'amount': widget.sortie.prix,
            'name': widget.sortie.title,
          });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final checkoutUrl = data['url'] as String;
        if (mounted) {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => StripePaymentPage(
                checkoutUrl: checkoutUrl,
                successUrl: 'http://192.168.1.19:3000/api/payments/success',
                cancelUrl: 'http://192.168.1.19:3000/api/payments/cancel',
                itemName: widget.sortie.title,
                amount: widget.sortie.prix,
              ),
            ),
          );
          if (result == true && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Inscription confirmée avec succès !'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context, true);
          }
        }
      } else {
        final errorMsg =
            jsonDecode(response.body)['message'] ??
            'Erreur lors de la préparation du paiement';
        throw Exception(errorMsg);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  Color get _statusColor {
    switch (widget.sortie.status) {
      case SortieStatus.upcoming:
        return Colors.blue;
      case SortieStatus.ongoing:
        return Colors.green;
      case SortieStatus.finished:
        return Colors.grey;
      case SortieStatus.cancelled:
        return Colors.red;
    }
  }

  String get _statusLabel {
    switch (widget.sortie.status) {
      case SortieStatus.upcoming:
        return 'À venir';
      case SortieStatus.ongoing:
        return 'En cours';
      case SortieStatus.finished:
        return 'Terminée';
      case SortieStatus.cancelled:
        return 'Annulée';
    }
  }

  @override
  Widget build(BuildContext context) {
    final fillRatio =
        widget.sortie.participants / widget.sortie.maxParticipants;
    return Scaffold(
      backgroundColor: Colors.green[700],
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Colors.green[100]!,
              Colors.green[300]!,
              Colors.green[500]!,
              Colors.green[700]!,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Back header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        widget.sortie.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _statusColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.white54),
                      ),
                      child: Text(
                        _statusLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Banner / Image Carousel
                      if (widget.sortie.images.isEmpty)
                        Container(
                          width: double.infinity,
                          height: 180,
                          decoration: BoxDecoration(
                            color: widget.sortie.color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white30),
                          ),
                          child: Icon(
                            widget.sortie.icon,
                            size: 72,
                            color: widget.sortie.color,
                          ),
                        )
                      else
                        Stack(
                          children: [
                            SizedBox(
                              height: 220,
                              child: PageView.builder(
                                itemCount: widget.sortie.images.length,
                                onPageChanged: (index) {
                                  setState(() {
                                    _currentPage = index + 1;
                                  });
                                },
                                itemBuilder: (context, index) {
                                  return Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 2,
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: Image.network(
                                        widget.sortie.normalizeUrl(
                                          widget.sortie.images[index],
                                        ),
                                        fit: BoxFit.cover,
                                        loadingBuilder:
                                            (context, child, loadingProgress) {
                                              if (loadingProgress == null)
                                                return child;
                                              return const Center(
                                                child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                              );
                                            },
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                Container(
                                                  color: Colors.grey[200],
                                                  child: const Icon(
                                                    Icons.image_not_supported,
                                                    size: 50,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            Positioned(
                              bottom: 12,
                              right: 15,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '$_currentPage/${widget.sortie.images.length}',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      const SizedBox(height: 16),

                      // Info card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border(
                            left: BorderSide(
                              color: widget.sortie.color,
                              width: 5,
                            ),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: widget.sortie.color.withOpacity(0.15),
                              blurRadius: 20,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Organizer
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: Colors.green[100],
                                child: Icon(
                                  Icons.person,
                                  color: Colors.green[700],
                                ),
                              ),
                              title: const Text(
                                'Organisateur',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              subtitle: Text(
                                widget.sortie.organizer,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            const Divider(),

                            // Date & time
                            _detailRow(
                              Icons.calendar_today,
                              'Date',
                              widget.sortie.date,
                            ),
                            const SizedBox(height: 10),
                            _detailRow(
                              Icons.access_time,
                              'Heure de départ',
                              widget.sortie.time,
                            ),
                            const SizedBox(height: 10),
                            _detailRow(
                              Icons.place,
                              'Lieu',
                              widget.sortie.location,
                            ),
                            const SizedBox(height: 10),
                            _detailRow(
                              Icons.payments_outlined,
                              'Prix de participation',
                              widget.sortie.prix > 0
                                  ? '${widget.sortie.prix.toStringAsFixed(2)} DT'
                                  : 'Gratuit',
                            ),
                            const Divider(height: 24),

                            // Description
                            const Text(
                              'Description',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.sortie.description,
                              style: const TextStyle(
                                color: Colors.black87,
                                height: 1.6,
                              ),
                            ),
                            const Divider(height: 24),

                            // Localisation sur la carte
                            const Text(
                              'Localisation',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Container(
                              height: 180,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.grey[200]!),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: FlutterMap(
                                  options: MapOptions(
                                    initialCenter: _getLatLng(
                                      widget.sortie.location,
                                    ),
                                    initialZoom: 12,
                                  ),
                                  children: [
                                    TileLayer(
                                      urlTemplate:
                                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                      userAgentPackageName:
                                          'com.example.pfe_app',
                                    ),
                                    MarkerLayer(
                                      markers: [
                                        Marker(
                                          point: _getLatLng(
                                            widget.sortie.location,
                                          ),
                                          width: 40,
                                          height: 40,
                                          child: Icon(
                                            Icons.location_on,
                                            color: Colors.red[700],
                                            size: 40,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const Divider(height: 24),

                            // Participants
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Participants',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '${widget.sortie.participants} / ${widget.sortie.maxParticipants}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: fillRatio >= 1
                                        ? Colors.red
                                        : Colors.green[700],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: fillRatio,
                                minHeight: 12,
                                backgroundColor: Colors.grey[200],
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  fillRatio >= 1
                                      ? Colors.red
                                      : Colors.green[600]!,
                                ),
                              ),
                            ),
                            const SizedBox(height: 30),
                            // Participation button - Hidden for guides
                            if (_userRole != 'guide' &&
                                _userRole != 'guide_sortie' &&
                                widget.sortie.status != SortieStatus.cancelled) ...[
                              if (widget.sortie.participants <
                                  widget.sortie.maxParticipants)
                                SizedBox(
                                  width: double.infinity,
                                  height: 55,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.green[700],
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      elevation: 4,
                                    ),
                                    onPressed: _isJoining ? null : _joinSortie,
                                    child: _isJoining
                                        ? const CircularProgressIndicator(
                                            color: Colors.white,
                                          )
                                        : Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              const Icon(
                                                Icons.payment,
                                                size: 20,
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                widget.sortie.prix > 0
                                                    ? 'Réserver & Payer ${widget.sortie.prix.toStringAsFixed(2)} DT'
                                                    : 'Rejoindre la sortie',
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                  ),
                                )
                              else
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.red[50],
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: Colors.red[200]!),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.error_outline,
                                        color: Colors.red[700],
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Complet (Capacité atteinte)',
                                        style: TextStyle(
                                          color: Colors.red[700],
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: Colors.green[700]),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
