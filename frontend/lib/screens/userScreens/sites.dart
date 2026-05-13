import 'package:flutter/material.dart';
import 'package:pfe_app/services/auth_service.dart';
import 'package:pfe_app/screens/userScreens/explore_page.dart';
import 'package:pfe_app/services/api_service.dart';
import 'package:pfe_app/config/api_config.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:pfe_app/widgets/input/custom_input.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:pfe_app/screens/userScreens/stripe_payment_page.dart';

// ─────────────────────────────────────────────
//  Data model
// ─────────────────────────────────────────────
class CampingSite {
  final int id;
  final String name;
  final String location;
  final String description;
  final double rating;
  final int capacity;
  final int reservationsCount;
  final double pricePerNight;
  final List<String> tags;
  final List<String> images;
  final IconData icon;
  final Color iconColor;

  const CampingSite({
    required this.id,
    required this.name,
    required this.location,
    required this.description,
    required this.rating,
    required this.capacity,
    required this.reservationsCount,
    required this.pricePerNight,
    required this.tags,
    required this.images,
    required this.icon,
    required this.iconColor,
  });

  factory CampingSite.fromJson(Map<String, dynamic> json) {
    // Determine icon and color based on name/tags keywords
    IconData icon = Icons.terrain;
    Color color = Colors.brown;
    final nameLower = (json['nom'] ?? '').toString().toLowerCase();

    // Parse tags (equipements)
    List<String> tags = [];
    if (json['equipements'] != null) {
      if (json['equipements'] is String) {
        try {
          final decoded = jsonDecode(json['equipements']);
          if (decoded is List) {
            tags = decoded.map((e) => e.toString()).toList();
          }
        } catch (_) {
          // If it's a simple comma-separated string
          tags = [json['equipements'].toString()];
        }
      } else if (json['equipements'] is List) {
        tags = (json['equipements'] as List).map((e) => e.toString()).toList();
      }
    }

    final allTextLower = nameLower + tags.join(' ').toLowerCase();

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
          // Fallback to comma separated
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

    if (allTextLower.contains('plage') || allTextLower.contains('mer')) {
      icon = Icons.beach_access;
      color = Colors.blue;
    } else if (allTextLower.contains('désert') ||
        allTextLower.contains('sahara')) {
      icon = Icons.wb_sunny;
      color = Colors.orange;
    } else if (allTextLower.contains('forêt') ||
        allTextLower.contains('bois')) {
      icon = Icons.forest;
      color = Colors.green;
    } else if (allTextLower.contains('lac') || allTextLower.contains('eau')) {
      icon = Icons.water;
      color = Colors.lightBlue;
    } else if (allTextLower.contains('nature') ||
        allTextLower.contains('parc')) {
      icon = Icons.park;
      color = Colors.teal;
    }

    return CampingSite(
      id: json['id'] ?? 0,
      name: json['nom'] ?? 'Inconnu',
      location: json['localisation'] ?? 'Inconnu',
      description: json['description'] ?? '',
      rating: double.tryParse(json['rating']?.toString() ?? '0.0') ?? 0.0,
      capacity: json['capacite'] ?? 0,
      reservationsCount:
          int.tryParse(json['reservations_count']?.toString() ?? '0') ?? 0,
      pricePerNight:
          double.tryParse(json['prix_nuit']?.toString() ?? '0.0') ?? 0.0,
      tags: tags,
      images: images,
      icon: icon,
      iconColor: color,
    );
  }

  String getFirstImageUrl() {
    if (images.isEmpty) return '';
    return normalizeUrl(images[0]);
  }

  String normalizeUrl(String url) {
    if (url.isEmpty) return '';

    // Clean URL
    String cleanUrl = url.trim().replaceAll('"', '').replaceAll("'", "");
    
    if (cleanUrl.startsWith('http')) {
      if (kIsWeb) return cleanUrl;
      
      final apiUri = Uri.parse(ApiConfig.baseUrl);
      final host = apiUri.host;

      if (cleanUrl.contains('localhost') || cleanUrl.contains('127.0.0.1')) {
        return cleanUrl
            .replaceAll('localhost', host)
            .replaceAll('127.0.0.1', host);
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
class Sites extends StatefulWidget {
  final bool onlyAssigned;
  final bool canGoBack;
  const Sites({super.key, this.onlyAssigned = false, this.canGoBack = false});

  @override
  State<Sites> createState() => _SitesState();
}

class _SitesState extends State<Sites> {
  String _search = '';
  String _activeFilter = 'Tous';
  List<CampingSite> _allSites = [];
  bool _isLoading = true;
  String? _error;

  static const _filters = [
    'Tous',
    'Nature',
    'Plage',
    'Montagne',
    'Désert',
    'Forêt',
  ];

  @override
  void initState() {
    super.initState();
    _fetchSites();
  }

  Future<void> _fetchSites() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = await AuthService.getCurrentUser();
      final assignedSiteId = user['site_id'];

      final response = await ApiService.get('/sites');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _allSites = data.map((json) => CampingSite.fromJson(json)).toList();

          if (widget.onlyAssigned) {
            _allSites = _allSites
                .where((s) => s.id.toString() == assignedSiteId)
                .toList();
          }

          _isLoading = false;
        });
      } else {
        setState(() {
          _error = 'Failed to load sites: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error connecting to server: $e';
          _isLoading = false;
        });
      }
    }
  }

  List<CampingSite> get _filtered {
    return _allSites.where((s) {
      final matchSearch =
          s.name.toLowerCase().contains(_search.toLowerCase()) ||
          s.location.toLowerCase().contains(_search.toLowerCase());
      final matchFilter =
          _activeFilter == 'Tous' ||
          s.tags.any(
            (t) => t.toLowerCase().contains(_activeFilter.toLowerCase()),
          );
      return matchSearch && matchFilter;
    }).toList();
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
                    Expanded(
                      child: Row(
                        children: [
                          if (widget.canGoBack)
                            IconButton(
                              icon: const Icon(
                                Icons.arrow_back_ios_new,
                                color: Colors.white,
                              ),
                              onPressed: () => Navigator.pop(context),
                            ),
                          Expanded(
                            child: Text(
                              widget.onlyAssigned
                                  ? 'Mon Site Assigné'
                                  : 'Sites de Camping',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Color.fromARGB(255, 255, 255, 255),
                                shadows: [
                                  Shadow(blurRadius: 4, color: Colors.black26),
                                ],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.refresh, color: Colors.white),
                          onPressed: _fetchSites,
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ExplorerPage(),
                              ),
                            );
                          },
                          child: const CircleAvatar(
                            backgroundColor: Colors.white24,
                            child: Icon(
                              Icons.map_outlined,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  _isLoading
                      ? 'Chargement...'
                      : '${_allSites.length} sites disponibles',
                  style: const TextStyle(
                    color: Color.fromARGB(255, 255, 255, 255),
                    fontSize: 13,
                  ),
                ),
              ),

              // ── Search bar ──
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AppSearchField(
                  hintText: 'Rechercher un site...',
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              const SizedBox(height: 12),

              // ── Filter chips ──
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filters.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final f = _filters[i];
                    final active = _activeFilter == f;
                    return GestureDetector(
                      onTap: () => setState(() => _activeFilter = f),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: active ? Colors.white : Colors.white24,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          f,
                          style: TextStyle(
                            color: active ? Colors.green[700] : Colors.white,
                            fontWeight: active
                                ? FontWeight.bold
                                : FontWeight.normal,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              // ── Site cards ──
              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    : _error != null
                    ? Center(
                        child: Text(
                          _error!,
                          style: const TextStyle(color: Colors.white),
                        ),
                      )
                    : _filtered.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.search_off,
                              size: 60,
                              color: Colors.white54,
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Aucun site trouvé',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                        itemCount: _filtered.length,
                        itemBuilder: (context, index) =>
                            _SiteCard(site: _filtered[index]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Site Card
// ─────────────────────────────────────────────
class _SiteCard extends StatelessWidget {
  final CampingSite site;
  const _SiteCard({required this.site});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => _SiteDetailPage(site: site)),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image or Icon circle
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: site.iconColor.withOpacity(0.12),
                    ),
                    child: site.images.isNotEmpty
                        ? Image.network(
                            site.getFirstImageUrl(),
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Center(
                                child: CircularProgressIndicator(
                                  value:
                                      loadingProgress.expectedTotalBytes != null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                            loadingProgress.expectedTotalBytes!
                                      : null,
                                  strokeWidth: 2,
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) => Icon(
                              site.icon,
                              color: site.iconColor,
                              size: 28,
                            ),
                          )
                        : Icon(site.icon, color: site.iconColor, size: 28),
                  ),
                ),
                const SizedBox(width: 14),
                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        site.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.place, size: 13, color: Colors.grey),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              site.location,
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Stars + review count
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              ...List.generate(5, (i) {
                                if (i < site.rating.floor()) {
                                  return Icon(
                                    Icons.star,
                                    size: 14,
                                    color: Colors.amber[600],
                                  );
                                } else if (i < site.rating) {
                                  return Icon(
                                    Icons.star_half,
                                    size: 14,
                                    color: Colors.amber[600],
                                  );
                                } else {
                                  return Icon(
                                    Icons.star_border,
                                    size: 14,
                                    color: Colors.amber[600],
                                  );
                                }
                              }),
                              const SizedBox(width: 4),
                              Text(
                                '${site.rating}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${site.pricePerNight} DT / nuit',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.green[700],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.people_outline,
                            size: 14,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${site.reservationsCount}/${site.capacity} places',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Tags
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: site.tags
                            .take(3)
                            .map(
                              (tag) => Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.green[200]!),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.green[700],
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Detail page
// ─────────────────────────────────────────────
class _SiteDetailPage extends StatefulWidget {
  final CampingSite site;
  const _SiteDetailPage({required this.site});

  @override
  State<_SiteDetailPage> createState() => _SiteDetailPageState();
}

class _SiteDetailPageState extends State<_SiteDetailPage> {
  int _currentPage = 1;
  bool _isReserving = false;
  String? _userRole;

  // Mapping des coordonnées réelles pour les sites connus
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

  LatLng _getLatLng(String siteName) {
    if (_siteLatLng.containsKey(siteName)) {
      return _siteLatLng[siteName]!;
    }
    // Fallback par défaut vers le centre de la Tunisie si non mappé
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

  Future<void> _reserveSite() async {
    setState(() => _isReserving = true);
    try {
      final user = await AuthService.getCurrentUser();
      final userId = user['id'];

      if (userId == null) {
        throw Exception('Veuillez vous reconnecter pour réserver');
      }

      final response =
          await ApiService.post('/payments/create-checkout-session', {
            'type': 'site',
            'id': widget.site.id,
            'user_id': userId,
            'amount': widget.site.pricePerNight,
            'name': widget.site.name,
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
                itemName: widget.site.name,
                amount: widget.site.pricePerNight,
              ),
            ),
          );
          if (result == true && mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Réservation confirmée avec succès !'),
                backgroundColor: Colors.green,
              ),
            );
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isReserving = false);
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
                ? [const Color(0xFFE8F5E9), Colors.white]
                : [const Color(0xFF1B5E20), const Color(0xFF121212)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with back button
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
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        widget.site.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.favorite_border,
                        color: Colors.white,
                      ),
                      onPressed: () {},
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
                      // Big icon banner or Image gallery
                      if (widget.site.images.isEmpty)
                        Container(
                          width: double.infinity,
                          height: 220,
                          decoration: BoxDecoration(
                            color: widget.site.iconColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.white30),
                          ),
                          child: Icon(
                            widget.site.icon,
                            size: 80,
                            color: widget.site.iconColor,
                          ),
                        )
                      else
                        Stack(
                          children: [
                            SizedBox(
                              height: 250,
                              child: PageView.builder(
                                itemCount: widget.site.images.length,
                                onPageChanged: (index) {
                                  setState(() {
                                    _currentPage = index + 1;
                                  });
                                },
                                itemBuilder: (context, index) {
                                  return Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(24),
                                      child: Image.network(
                                        widget.site.normalizeUrl(
                                          widget.site.images[index],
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
                              right: 20,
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
                                  '$_currentPage/${widget.site.images.length}',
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

                      // White card with info
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Location
                            Row(
                              children: [
                                Icon(
                                  Icons.place,
                                  color: Colors.green[700],
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    widget.site.location,
                                    style: TextStyle(
                                      color: Colors.green[700],
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Rating row
                            Row(
                              children: [
                                ...List.generate(5, (i) {
                                  if (i < widget.site.rating.floor()) {
                                    return Icon(
                                      Icons.star,
                                      size: 18,
                                      color: Colors.amber[600],
                                    );
                                  } else if (i < widget.site.rating) {
                                    return Icon(
                                      Icons.star_half,
                                      size: 18,
                                      color: Colors.amber[600],
                                    );
                                  } else {
                                    return Icon(
                                      Icons.star_border,
                                      size: 18,
                                      color: Colors.amber[600],
                                    );
                                  }
                                }),
                                const SizedBox(width: 8),
                                Text(
                                  '${widget.site.rating}',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            // Price and Capacity
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.people,
                                      color: Colors.grey,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Occupé: ${widget.site.reservationsCount} / ${widget.site.capacity}',
                                      style: const TextStyle(
                                        color: Colors.grey,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(
                                      Icons.check_circle_outline,
                                      color: Colors.green,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Restant: ${widget.site.capacity - widget.site.reservationsCount}',
                                      style: const TextStyle(
                                        color: Colors.green,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green[50],
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: Colors.green[200]!,
                                    ),
                                  ),
                                  child: Text(
                                    '${widget.site.pricePerNight} DT / nuit',
                                    style: TextStyle(
                                      color: Colors.green[800],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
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
                              widget.site.description.isNotEmpty
                                  ? widget.site.description
                                  : 'Aucune description disponible pour ce site.',
                              style: const TextStyle(
                                color: Colors.black87,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Tags
                            if (widget.site.tags.isNotEmpty) ...[
                              const Text(
                                'Catégories & Équipements',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: widget.site.tags
                                    .map(
                                      (tag) => Chip(
                                        label: Text(tag),
                                        backgroundColor: Colors.green[50],
                                        labelStyle: TextStyle(
                                          color: Colors.green[800],
                                        ),
                                        side: BorderSide(
                                          color: Colors.green[200]!,
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],

                            // Localisation sur la carte
                            const SizedBox(height: 24),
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
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: FlutterMap(
                                  options: MapOptions(
                                    initialCenter: _getLatLng(widget.site.name),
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
                                          point: _getLatLng(widget.site.name),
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

                            // Full Gallery Section
                            if (widget.site.images.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              const Text(
                                'Galerie Photos',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                height: 100,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: widget.site.images.length,
                                  itemBuilder: (context, i) => Container(
                                    width: 130,
                                    margin: const EdgeInsets.only(right: 12),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        widget.site.normalizeUrl(
                                          widget.site.images[i],
                                        ),
                                        fit: BoxFit.cover,
                                        errorBuilder:
                                            (context, error, stackTrace) =>
                                                Container(
                                                  color: Colors.grey[200],
                                                  child: const Icon(
                                                    Icons.broken_image,
                                                  ),
                                                ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // CTA button - Hidden for guides (Camping and Outing guides)
                      if (_userRole != 'guide' &&
                          _userRole != 'guide_sortie') ...[
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[700],
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 4,
                            ),
                            onPressed:
                                (_isReserving ||
                                    widget.site.reservationsCount >=
                                        widget.site.capacity)
                                ? null
                                : _reserveSite,
                            child: _isReserving
                                ? const SizedBox(
                                    width: 22,
                                    height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.payment, size: 22),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Réserver & Payer ${widget.site.pricePerNight.toStringAsFixed(2)} DT/nuit',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        if (widget.site.reservationsCount >=
                            widget.site.capacity)
                          Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Center(
                              child: Text(
                                'Ce site est complet',
                                style: TextStyle(
                                  color: Colors.red[700],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                      ],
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
}
