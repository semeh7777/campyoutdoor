import 'package:flutter/material.dart';
import 'package:pfe_app/screens/userScreens/explore_page.dart';
import 'package:pfe_app/services/api_service.dart';
import 'dart:convert';

// ─────────────────────────────────────────────
//  Data model
// ─────────────────────────────────────────────
enum SortieStatus { upcoming, ongoing, finished, cancelled }

class Sortie {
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

  const Sortie({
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
  });

  factory Sortie.fromJson(Map<String, dynamic> json) {
    SortieStatus status;
    switch (json['status']) {
      case 'upcoming': status = SortieStatus.upcoming; break;
      case 'ongoing': status = SortieStatus.ongoing; break;
      case 'finished': status = SortieStatus.finished; break;
      case 'cancelled': status = SortieStatus.cancelled; break;
      default: status = SortieStatus.upcoming;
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

    return Sortie(
      title: json['titre'],
      organizer: json['organisateur_nom'] ?? 'Inconnu',
      location: json['localisation'],
      date: json['date_sortie'].toString().split('T')[0], // Extract YYYY-MM-DD
      time: json['heure'].toString().substring(0, 5), // Extract HH:mm
      participants: json['participants'],
      maxParticipants: json['max_participants'],
      status: status,
      description: json['description'] ?? '',
      icon: icon,
      color: color,
    );
  }
}

 List<Sortie> _allSorties = []; // Now a mutable list for future sync if needed, though we use FutureBuilder

// ─────────────────────────────────────────────
//  Main screen
// ─────────────────────────────────────────────
class Sorties extends StatefulWidget {
  const Sorties({super.key});

  @override
  State<Sorties> createState() => _SortiesState();
}

class _SortiesState extends State<Sorties> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _search = '';
  late Future<List<Sortie>> _sortiesFuture;

  static const _tabs = ['Toutes', 'À venir', 'En cours', 'Terminées'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    // fetch once and cache the future
    _sortiesFuture = _fetchSorties();
    // also keep global count updated when results arrive
    _sortiesFuture.then((list) {
      if (mounted) {
        setState(() {
          _allSorties = list;
        });
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<List<Sortie>> _fetchSorties() async {
    try {
      final response = await ApiService.get('/sorties');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Sortie.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching sorties: $e');
      return [];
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
            .where((s) =>
                s.status == SortieStatus.finished ||
                s.status == SortieStatus.cancelled)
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
                ? [const Color.fromARGB(255, 168, 215, 172), const Color.fromARGB(255, 255, 255, 255)]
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
                    // Show a back arrow when this screen can pop (e.g. navigated from home)
                    if (Navigator.canPop(context))
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      )
                    else
                      const SizedBox(width: 40), // reserve space when no icon so title stays centred
                    const Expanded(
                      child: Text(
                        'Mes Sorties',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [Shadow(blurRadius: 4, color: Colors.black26)],
                        ),
                      ),
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Nouvelle'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.green[700],
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const CreateOutingPage())) ,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  '${_allSorties.length} sorties au total',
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
                      fontWeight: FontWeight.bold, fontSize: 12),
                  unselectedLabelStyle: const TextStyle(fontSize: 12),
                  dividerColor: Colors.transparent,
                  tabs: _tabs.map((t) => Tab(text: t)).toList(),
                ),
              ),
              const SizedBox(height: 12),

              // ── List ──
              Expanded(
                child: FutureBuilder<List<Sortie>>(
                  future: _sortiesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator(color: Colors.white));
                    }
                    if (snapshot.hasError || !snapshot.hasData) {
                      return const Center(child: Text('Erreur de chargement', style: TextStyle(color: Colors.white)));
                    }
                    final allFetched = snapshot.data!;
                    // _allSorties already updated by initial future callback,
                    // no need to setState here (avoids rebuild loop)

                    return TabBarView(
                      controller: _tabController,
                      children: List.generate(
                        _tabs.length,
                        (i) => AnimatedBuilder(
                          animation: _tabController,
                          builder: (context, _) {
                            final items = _filtered(allFetched, i);
                            if (items.isEmpty) {
                              return const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.event_busy,
                                        size: 60, color: Colors.white54),
                                    SizedBox(height: 12),
                                    Text(
                                      'Aucune sortie trouvée',
                                      style: TextStyle(
                                          color: Colors.white70, fontSize: 16),
                                    ),
                                  ],
                                ),
                              );
                            }
                            return ListView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                              itemCount: items.length,
                              itemBuilder: (context, index) =>
                                  _SortieCard(sortie: items[index]),
                            );
                          },
                        ),
                      ),
                    );
                  }
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ignore: unused_element
  void _showCreateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Nouvelle sortie',
          style:
              TextStyle(color: Colors.green[700], fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Fonctionnalité bientôt disponible !'),
            const SizedBox(height: 12),
            Icon(Icons.construction, color: Colors.green[400], size: 48),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Fermer', style: TextStyle(color: Colors.green[700])),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Sortie Card
// ─────────────────────────────────────────────
class _SortieCard extends StatelessWidget {
  final Sortie sortie;
  const _SortieCard({required this.sortie});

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
        border: Border(
          left: BorderSide(color: sortie.color, width: 5),
        ),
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
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => _SortieDetailPage(sortie: sortie)),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: sortie.color.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(sortie.icon, color: sortie.color, size: 26),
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
                                fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Par ${sortie.organizer}',
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    // Status chip
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                        border:
                            Border.all(color: _statusColor.withOpacity(0.4)),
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
                Row(
                  children: [
                    _infoChip(Icons.calendar_today, sortie.date),
                    const SizedBox(width: 12),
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
                          style:
                              const TextStyle(fontSize: 12, color: Colors.grey),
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
class _SortieDetailPage extends StatelessWidget {
  final Sortie sortie;
  const _SortieDetailPage({required this.sortie});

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
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Text(
                        sortie.title,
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
                          horizontal: 10, vertical: 4),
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
                            fontWeight: FontWeight.bold),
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
                      // Banner
                      Container(
                        width: double.infinity,
                        height: 160,
                        decoration: BoxDecoration(
                          color: sortie.color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white30),
                        ),
                        child: Icon(sortie.icon, size: 72, color: sortie.color),
                      ),
                      const SizedBox(height: 16),

                      // Info card
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border(
                            left: BorderSide(color: sortie.color, width: 5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: sortie.color.withOpacity(0.15),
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
                                child: Icon(Icons.person,
                                    color: Colors.green[700]),
                              ),
                              title: const Text('Organisateur',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.grey)),
                              subtitle: Text(
                                sortie.organizer,
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87),
                              ),
                            ),
                            const Divider(),

                            // Date & time
                            _detailRow(
                                Icons.calendar_today, 'Date', sortie.date),
                            const SizedBox(height: 10),
                            _detailRow(Icons.access_time, 'Heure de départ',
                                sortie.time),
                            const SizedBox(height: 10),
                            _detailRow(Icons.place, 'Lieu', sortie.location),
                            const Divider(height: 24),

                            // Description
                            const Text(
                              'Description',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(sortie.description,
                                style: const TextStyle(
                                    color: Colors.black87, height: 1.6)),
                            const Divider(height: 24),

                            // Participants
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Participants',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  '${sortie.participants} / ${sortie.maxParticipants}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: fillRatio >= 1
                                        ? Colors.red
                                        : Colors.green[700],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: fillRatio,
                                minHeight: 10,
                                backgroundColor: Colors.grey[200],
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  fillRatio >= 1
                                      ? Colors.red
                                      : Colors.green[500]!,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // CTA
                      if (sortie.status == SortieStatus.upcoming)
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.group_add),
                            label: const Text(
                              'Rejoindre la sortie',
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: fillRatio >= 1
                                  ? Colors.grey
                                  : Colors.green[700],
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14)),
                            ),
                            onPressed: fillRatio >= 1
                                ? null
                                : () => Navigator.pop(context),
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

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.green[700]),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(fontSize: 11, color: Colors.grey)),
            Text(value,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          ],
        ),
      ],
    );
  }
}
