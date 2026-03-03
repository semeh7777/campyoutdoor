import 'package:flutter/material.dart';
import 'package:pfe_app/screens/explore_page.dart';

// ─────────────────────────────────────────────
//  Data model
// ─────────────────────────────────────────────
class CampingSite {
  final String name;
  final String location;
  final String description;
  final double rating;
  final int reviewCount;
  final List<String> tags;
  final IconData icon;
  final Color iconColor;

  const CampingSite({
    required this.name,
    required this.location,
    required this.description,
    required this.rating,
    required this.reviewCount,
    required this.tags,
    required this.icon,
    required this.iconColor,
  });
}

const List<CampingSite> _allSites = [
  CampingSite(
    name: 'Parc National Ichkeul',
    location: 'Bizerte, Tunisie',
    description:
        'Un site naturel exceptionnel classé au patrimoine mondial de l\'UNESCO, idéal pour observer les oiseaux migrateurs et profiter d\'une nature préservée.',
    rating: 4.8,
    reviewCount: 124,
    tags: ['Nature', 'Lac', 'UNESCO'],
    icon: Icons.park,
    iconColor: Colors.green,
  ),
  CampingSite(
    name: 'Jebel Zaghouan',
    location: 'Zaghouan, Tunisie',
    description:
        'Randonnée au sommet du Jebel Zaghouan avec une vue panoramique imprenable. Parfait pour les amateurs de trekking et d\'escalade.',
    rating: 4.5,
    reviewCount: 87,
    tags: ['Montagne', 'Randonnée', 'Vue panoramique'],
    icon: Icons.terrain,
    iconColor: Colors.brown,
  ),
  CampingSite(
    name: 'Plage de Sidi Ali El Mekki',
    location: 'Ghar el Melh, Tunisie',
    description:
        'Une des plus belles plages sauvages de Tunisie, avec un lagon aux eaux turquoise parfait pour le camping en bord de mer.',
    rating: 4.7,
    reviewCount: 215,
    tags: ['Plage', 'Mer', 'Sauvage'],
    icon: Icons.beach_access,
    iconColor: Colors.blue,
  ),
  CampingSite(
    name: 'Forêt de Ain Snoussi',
    location: 'Jendouba, Tunisie',
    description:
        'Une forêt de chênes lièges dense, idéale pour un camping en famille avec des sentiers balisés et une faune locale riche.',
    rating: 4.3,
    reviewCount: 56,
    tags: ['Forêt', 'Famille', 'Sentiers'],
    icon: Icons.forest,
    iconColor: Colors.green,
  ),
  CampingSite(
    name: 'Désert de Douz',
    location: 'Kébili, Tunisie',
    description:
        'Vivez l\'expérience unique de dormir sous les étoiles du Sahara, avec des balades en chameau et des couchers de soleil spectaculaires.',
    rating: 4.9,
    reviewCount: 342,
    tags: ['Désert', 'Sahara', 'Étoiles'],
    icon: Icons.wb_sunny,
    iconColor: Colors.orange,
  ),
  CampingSite(
    name: 'Gorges de Selja',
    location: 'Gafsa, Tunisie',
    description:
        'Des gorges spectaculaires traversées par un train historique. Idéal pour explorer des paysages rocheux grandioses.',
    rating: 4.4,
    reviewCount: 78,
    tags: ['Gorges', 'Roche', 'Aventure'],
    icon: Icons.landscape,
    iconColor: Colors.deepOrange,
  ),
];

// ─────────────────────────────────────────────
//  Main screen
// ─────────────────────────────────────────────
class Sites extends StatefulWidget {
  const Sites({super.key});

  @override
  State<Sites> createState() => _SitesState();
}

class _SitesState extends State<Sites> {
  String _search = '';
  String _activeFilter = 'Tous';

  static const _filters = [
    'Tous',
    'Nature',
    'Plage',
    'Montagne',
    'Désert',
    'Forêt'
  ];

  List<CampingSite> get _filtered {
    return _allSites.where((s) {
      final matchSearch =
          s.name.toLowerCase().contains(_search.toLowerCase()) ||
              s.location.toLowerCase().contains(_search.toLowerCase());
      final matchFilter = _activeFilter == 'Tous' ||
          s.tags.any(
              (t) => t.toLowerCase().contains(_activeFilter.toLowerCase()));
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
                    const Text(
                      'Sites de Camping',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color.fromARGB(255, 255, 255, 255),
                        shadows: [Shadow(blurRadius: 4, color: Colors.black26)],
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const ExplorerPage()),
                        );
                      },
                      child: const CircleAvatar(
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.map_outlined, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Text(
                  '${_allSites.length} sites disponibles',
                  style: const TextStyle(color: Color.fromARGB(255, 255, 255, 255), fontSize: 13),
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
                      hintText: 'Rechercher un site...',
                      hintStyle: TextStyle(color: Colors.grey[400]),
                      prefixIcon: Icon(Icons.search, color: Colors.green[700]),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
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
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: active ? Colors.white : Colors.white24,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          f,
                          style: TextStyle(
                            color: active ? Colors.green[700] : Colors.white,
                            fontWeight:
                                active ? FontWeight.bold : FontWeight.normal,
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
                child: _filtered.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.search_off,
                                size: 60, color: Colors.white54),
                            SizedBox(height: 12),
                            Text(
                              'Aucun site trouvé',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 16),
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
                // Icon circle
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: site.iconColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(site.icon, color: site.iconColor, size: 28),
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
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.place, size: 13, color: Colors.grey),
                          const SizedBox(width: 3),
                          Text(
                            site.location,
                            style: const TextStyle(
                                color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Stars + review count
                      Row(
                        children: [
                          ...List.generate(5, (i) {
                            if (i < site.rating.floor()) {
                              return Icon(Icons.star,
                                  size: 14, color: Colors.amber[600]);
                            } else if (i < site.rating) {
                              return Icon(Icons.star_half,
                                  size: 14, color: Colors.amber[600]);
                            } else {
                              return Icon(Icons.star_border,
                                  size: 14, color: Colors.amber[600]);
                            }
                          }),
                          const SizedBox(width: 4),
                          Text(
                            '${site.rating} (${site.reviewCount})',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Tags
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: site.tags
                            .map(
                              (tag) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.green[50],
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.green[200]!),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                      fontSize: 10, color: Colors.green[700]),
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
class _SiteDetailPage extends StatelessWidget {
  final CampingSite site;
  const _SiteDetailPage({required this.site});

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
                      icon: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        site.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.favorite_border,
                          color: Colors.white),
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
                      // Big icon banner
                      Container(
                        width: double.infinity,
                        height: 180,
                        decoration: BoxDecoration(
                          color: site.iconColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white30),
                        ),
                        child: Icon(site.icon, size: 80, color: site.iconColor),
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
                                Icon(Icons.place,
                                    color: Colors.green[700], size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  site.location,
                                  style: TextStyle(
                                      color: Colors.green[700],
                                      fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Rating row
                            Row(
                              children: [
                                ...List.generate(5, (i) {
                                  if (i < site.rating.floor()) {
                                    return Icon(Icons.star,
                                        size: 18, color: Colors.amber[600]);
                                  } else if (i < site.rating) {
                                    return Icon(Icons.star_half,
                                        size: 18, color: Colors.amber[600]);
                                  } else {
                                    return Icon(Icons.star_border,
                                        size: 18, color: Colors.amber[600]);
                                  }
                                }),
                                const SizedBox(width: 8),
                                Text(
                                  '${site.rating}  •  ${site.reviewCount} avis',
                                  style: const TextStyle(
                                      color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            ),
                            const Divider(height: 24),

                            // Description
                            const Text(
                              'Description',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              site.description,
                              style: const TextStyle(
                                  color: Colors.black87, height: 1.6),
                            ),
                            const SizedBox(height: 16),

                            // Tags
                            const Text(
                              'Catégories',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: site.tags
                                  .map(
                                    (tag) => Chip(
                                      label: Text(tag),
                                      backgroundColor: Colors.green[50],
                                      labelStyle:
                                          TextStyle(color: Colors.green[800]),
                                      side:
                                          BorderSide(color: Colors.green[200]!),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // CTA button
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.calendar_today),
                          label: const Text(
                            'Planifier une sortie ici',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green[700],
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () => Navigator.pop(context),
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
}
