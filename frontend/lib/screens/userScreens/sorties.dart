import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/provider/sortie_provider.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:pfe_app/models/outing_model.dart';
import 'package:pfe_app/provider/payment_provider.dart';
import 'package:pfe_app/screens/userScreens/create_outing_page.dart';
import 'package:pfe_app/config/api_config.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:pfe_app/screens/userScreens/stripe_payment_page.dart';
import 'package:pfe_app/widgets/evaluation_section.dart';

// ─────────────────────────────────────────────
//  Data model
// ─────────────────────────────────────────────
// Sortie model is now OutingModel from lib/models/outing_model.dart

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
  static const _tabs = ['Toutes', 'À venir', 'En cours', 'Terminées'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SortieProvider>().fetchSorties();
    });
  }

  List<OutingModel> _getFiltered(List<OutingModel> sorties, int tabIndex, String? assignedId, String? currentUserId, String? currentUserName) {
    var filtered = sorties;
    
    if (widget.onlyAssigned) {
      final nameLower = currentUserName?.toLowerCase().trim();
      filtered = filtered.where((s) {
        final isAssigned = (assignedId != null && s.id.toString() == assignedId);
        final isOrganizerId = (currentUserId != null && s.organizerId?.toString() == currentUserId);
        final isOrganizerName = (nameLower != null && s.organisateurNom?.toLowerCase().trim() == nameLower);
        return isAssigned || isOrganizerId || isOrganizerName;
      }).toList();
    }

    final bySearch = filtered.where((s) {
      return s.titre.toLowerCase().contains(_search.toLowerCase()) ||
          (s.localisation ?? '').toLowerCase().contains(_search.toLowerCase());
    }).toList();

    switch (tabIndex) {
      case 1:
        return bySearch.where((s) => s.status == 'upcoming').toList();
      case 2:
        return bySearch.where((s) => s.status == 'ongoing').toList();
      case 3:
        return bySearch.where((s) => s.status == 'finished' || s.status == 'cancelled').toList();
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
                    Expanded(
                      child: Text(
                        widget.onlyAssigned
                            ? 'Mes Sorties '
                            : 'Toutes les Sorties',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [Shadow(blurRadius: 4, color: Colors.black26)],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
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
                          context.read<SortieProvider>().fetchSorties();
                        }
                      },
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Consumer<SortieProvider>(
                  builder: (context, provider, _) {
                    return Text(
                      '${provider.sorties.length} sorties au total',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    );
                  },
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
                child: Consumer2<SortieProvider, AuthProvider>(
                  builder: (context, sortieProvider, authProvider, _) {
                    if (sortieProvider.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      );
                    }

                    return TabBarView(
                      controller: _tabController,
                      children: List.generate(
                        _tabs.length,
                        (i) {
                          final items = _getFiltered(
                            sortieProvider.sorties,
                            i,
                            authProvider.user?.sortieId?.toString(),
                            authProvider.user?.id.toString(),
                            authProvider.user?.name,
                          );

                          if (items.isEmpty) {
                            return const Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.event_busy, size: 60, color: Colors.white54),
                                  SizedBox(height: 12),
                                  Text('Aucune sortie trouvée', style: TextStyle(color: Colors.white70, fontSize: 16)),
                                ],
                              ),
                            );
                          }

                          return ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: items.length,
                            itemBuilder: (_, index) => _SortieCard(
                              sortie: items[index],
                              onRefresh: () => context.read<SortieProvider>().fetchSorties(),
                            ),
                          );
                        },
                      ),
                    );
                  },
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
  final OutingModel sortie;
  final VoidCallback? onRefresh;
  const _SortieCard({required this.sortie, this.onRefresh});

  Color get _statusColor {
    switch (sortie.status) {
      case 'upcoming': return Colors.blue;
      case 'ongoing': return Colors.green;
      case 'finished': return Colors.grey;
      case 'cancelled': return Colors.red;
      default: return Colors.blue;
    }
  }

  String get _statusLabel {
    switch (sortie.status) {
      case 'upcoming': return 'À venir';
      case 'ongoing': return 'En cours';
      case 'finished': return 'Terminée';
      case 'cancelled': return 'Annulée';
      default: return 'À venir';
    }
  }

  @override
  Widget build(BuildContext context) {
    final fillRatio = (sortie.participants ?? 0) / (sortie.maxParticipants ?? 1);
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
                                sortie.getFirstImageUrl(),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Icon(sortie.icon, color: sortie.color, size: 26),
                              )
                            : Icon(sortie.icon, color: sortie.color, size: 26),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            sortie.titre,
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Par ${sortie.organisateurNom ?? "Inconnu"}',
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.star, size: 14, color: Colors.amber[600]),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  '${sortie.rating.toStringAsFixed(1)} (${sortie.reviewCount})',
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _statusColor.withOpacity(0.4)),
                      ),
                      child: Text(
                        _statusLabel,
                        style: TextStyle(color: _statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  children: [
                    _infoChip(Icons.calendar_today, sortie.dateSortie ?? ""),
                    _infoChip(Icons.access_time, sortie.heure ?? ""),
                  ],
                ),
                const SizedBox(height: 6),
                _infoChip(Icons.place, sortie.localisation ?? ""),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.group, size: 14, color: Colors.grey),
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              '${sortie.participants ?? 0} / ${sortie.maxParticipants ?? 0} participants',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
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
  final OutingModel sortie;
  const _SortieDetailPage({required this.sortie});

  @override
  State<_SortieDetailPage> createState() => _SortieDetailPageState();
}

class _SortieDetailPageState extends State<_SortieDetailPage> {
  bool _isJoining = false;
  int _currentPage = 1;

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
    return const LatLng(33.8869, 9.5375);
  }

  Future<void> _joinSortie() async {
    setState(() => _isJoining = true);
    try {
      final authProvider = context.read<AuthProvider>();
      final userId = authProvider.user?.id.toString();

      if (userId == null) {
        throw Exception('Veuillez vous reconnecter pour rejoindre une sortie');
      }

      final checkoutUrl = await context.read<PaymentProvider>().createCheckoutSession(
        type: 'sortie',
        id: widget.sortie.id,
        userId: userId,
        amount: widget.sortie.prix ?? 0.0,
        name: widget.sortie.titre,
      );

      if (checkoutUrl != null && mounted) {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => StripePaymentPage(
              checkoutUrl: checkoutUrl,
              successUrl: ApiConfig.successUrl,
              cancelUrl: ApiConfig.cancelUrl,
              itemName: widget.sortie.titre,
              amount: widget.sortie.prix ?? 0.0,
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
      } else {
        throw Exception(context.read<PaymentProvider>().error ?? 'Erreur lors de la préparation du paiement');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    } finally {
      if (mounted) setState(() => _isJoining = false);
    }
  }

  Color get _statusColor {
    switch (widget.sortie.status) {
      case 'upcoming': return Colors.blue;
      case 'ongoing': return Colors.green;
      case 'finished': return Colors.grey;
      case 'cancelled': return Colors.red;
      default: return Colors.blue;
    }
  }

  String get _statusLabel {
    switch (widget.sortie.status) {
      case 'upcoming': return 'À venir';
      case 'ongoing': return 'En cours';
      case 'finished': return 'Terminée';
      case 'cancelled': return 'Annulée';
      default: return 'À venir';
    }
  }

  @override
  Widget build(BuildContext context) {
    final fillRatio = (widget.sortie.participants ?? 0) / (widget.sortie.maxParticipants ?? 1);
    final userRole = context.watch<AuthProvider>().user?.role;
    final isFull = (widget.sortie.participants ?? 0) >= (widget.sortie.maxParticipants ?? 1);
    final canJoin = userRole != 'guide' && widget.sortie.status == 'upcoming' && !isFull;

    return Scaffold(
      backgroundColor: Colors.green[700],
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green[100]!, Colors.green[300]!, Colors.green[500]!, Colors.green[700]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        widget.sortie.titre,
                        style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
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
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border(left: BorderSide(color: widget.sortie.color, width: 5)),
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(backgroundColor: Colors.green[100], child: Icon(Icons.person, color: Colors.green[700])),
                              title: const Text('Organisateur', style: TextStyle(fontSize: 12, color: Colors.grey)),
                              subtitle: Text(
                                widget.sortie.organisateurNom ?? "Inconnu",
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87),
                              ),
                            ),
                            const Divider(),

                            // Date & time
                            _detailRow(
                              Icons.calendar_today,
                              'Date',
                              widget.sortie.dateSortie ?? "",
                            ),
                            const SizedBox(height: 10),
                            _detailRow(
                              Icons.access_time,
                              'Heure de départ',
                              widget.sortie.heure ?? "",
                            ),
                            const SizedBox(height: 10),
                            _detailRow(
                              Icons.place,
                              'Lieu',
                              widget.sortie.localisation ?? "",
                            ),
                            const SizedBox(height: 10),
                            _detailRow(
                              Icons.payments_outlined,
                              'Prix de participation',
                              (widget.sortie.prix ?? 0.0) > 0
                                  ? '${widget.sortie.prix?.toStringAsFixed(2)} DT'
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
                              widget.sortie.description ?? "",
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
                                      widget.sortie.localisation ?? "",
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
                                            widget.sortie.localisation ?? "",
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
                            // Gallery
                            if (widget.sortie.images.isNotEmpty) ...[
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
                                  itemCount: widget.sortie.images.length,
                                  itemBuilder: (context, i) => Container(
                                    width: 130,
                                    margin: const EdgeInsets.only(right: 12),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.network(
                                        ApiConfig.normalizeUrl(
                                          widget.sortie.images[i],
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
                              const Divider(height: 24),
                             
                             // Evaluation Section
                             EvaluationSection(
                               type: 'sortie',
                               id: widget.sortie.id,
                               onEvaluationSubmitted: () {
                                 context.read<SortieProvider>().fetchSorties();
                               },
                             ),

                             const Divider(height: 24),
                            ],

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
                            if (userRole != 'guide' &&
                                userRole != 'guide_sortie' &&
                                widget.sortie.status != 'cancelled') ...[
                              if ((widget.sortie.participants ?? 0) <
                                  (widget.sortie.maxParticipants ?? 0))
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
                                              Flexible(
                                                child: Text(
                                                  (widget.sortie.prix ?? 0.0) > 0
                                                      ? 'Réserver & Payer ${(widget.sortie.prix ?? 0.0).toStringAsFixed(2)} DT'
                                                      : 'Rejoindre la sortie',
                                                  style: const TextStyle(
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  overflow: TextOverflow.ellipsis,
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
                                      Flexible(
                                        child: Text(
                                          'Complet (Capacité atteinte)',
                                          style: TextStyle(
                                            color: Colors.red[700],
                                            fontWeight: FontWeight.bold,
                                          ),
                                          overflow: TextOverflow.ellipsis,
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
        Expanded(
          child: Column(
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
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
