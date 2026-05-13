import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/provider/site_provider.dart';
import 'package:pfe_app/models/site_model.dart';
import 'package:pfe_app/screens/userScreens/create_outing_page.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class ExplorerPage extends StatefulWidget {
  const ExplorerPage({super.key});

  @override
  State<ExplorerPage> createState() => _ExplorerPageState();
}

class _ExplorerPageState extends State<ExplorerPage> {
  int _selectedSite = -1;
  final MapController _mapController = MapController();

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SiteProvider>().fetchSites();
    });
  }

  LatLng _getLatLng(String siteName) {
    if (_siteLatLng.containsKey(siteName)) {
      return _siteLatLng[siteName]!;
    }
    // Fallback par défaut vers le centre de la Tunisie si non mappé
    return const LatLng(33.8869, 9.5375);
  }

  void _onSiteTapped(int index, List<SiteModel> sites) {
    setState(() {
      if (_selectedSite == index) {
        _selectedSite = -1;
      } else {
        _selectedSite = index;
        // Centrer la carte sur le site sélectionné
        _mapController.move(_getLatLng(sites[index].nom), 10.0);
      }
    });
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
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 16, 0),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Explorer les sites',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(Icons.filter_list, color: Colors.white),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Carte OpenStreetMap
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      children: [
                        Consumer<SiteProvider>(
                          builder: (context, siteProvider, _) {
                            if (siteProvider.isLoading) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: Colors.green,
                                ),
                              );
                            } else if (siteProvider.error != null) {
                              return Center(
                                child: Text(
                                  siteProvider.error!,
                                  style: const TextStyle(color: Colors.black54),
                                ),
                              );
                            } else {
                              return FlutterMap(
                                mapController: _mapController,
                                options: MapOptions(
                                  initialCenter: const LatLng(35.0, 9.5),
                                  initialZoom: 6.5,
                                  onTap: (_, __) => setState(() => _selectedSite = -1),
                                ),
                                children: [
                                  TileLayer(
                                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                    userAgentPackageName: 'com.example.pfe_app',
                                  ),
                                  MarkerLayer(
                                    markers: siteProvider.sites.asMap().entries.map((entry) {
                                      final i = entry.key;
                                      final site = entry.value;
                                      final selected = _selectedSite == i;
                                      return Marker(
                                        point: _getLatLng(site.nom),
                                        width: 80,
                                        height: 80,
                                        child: GestureDetector(
                                          onTap: () => _onSiteTapped(i, siteProvider.sites),
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              AnimatedContainer(
                                                duration: const Duration(milliseconds: 200),
                                                padding: const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                  color: selected ? site.iconColor : Colors.white,
                                                  shape: BoxShape.circle,
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black.withValues(alpha: 0.2),
                                                      blurRadius: 8,
                                                      offset: const Offset(0, 3),
                                                    ),
                                                  ],
                                                  border: Border.all(
                                                    color: selected ? Colors.white : site.iconColor,
                                                    width: 2,
                                                  ),
                                                ),
                                                child: Icon(
                                                  site.icon,
                                                  color: selected ? Colors.white : site.iconColor,
                                                  size: selected ? 24 : 18,
                                                ),
                                              ),
                                              if (selected)
                                                Container(
                                                  margin: const EdgeInsets.only(top: 4),
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius: BorderRadius.circular(8),
                                                    boxShadow: [
                                                      BoxShadow(
                                                        color: Colors.black.withValues(alpha: 0.1),
                                                        blurRadius: 4,
                                                      ),
                                                    ],
                                                  ),
                                                  child: Text(
                                                    site.nom,
                                                    style: const TextStyle(
                                                      fontSize: 10,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  ),
                                ],
                              );
                            }
                          },
                        ),

                        // Map title overlay
                        Positioned(
                          top: 12,
                          left: 12,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '🗺️  Tunisie',
                              style: TextStyle(
                                color: Colors.green[800],
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 12,
                          right: 12,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  _mapController.move(_mapController.camera.center, _mapController.camera.zoom + 1);
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.1),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.add,
                                    color: Colors.green[700],
                                    size: 18,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  _mapController.move(_mapController.camera.center, _mapController.camera.zoom - 1);
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  margin: const EdgeInsets.only(bottom: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.1),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.remove,
                                    color: Colors.green[700],
                                    size: 18,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  _mapController.move(const LatLng(35.0, 9.5), 6.5);
                                  setState(() => _selectedSite = -1);
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.1),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.my_location,
                                    color: Colors.green[700],
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Selected site card OR site list
              Expanded(
                flex: 4,
                child: Consumer<SiteProvider>(
                  builder: (context, siteProvider, _) {
                    if (siteProvider.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(color: Colors.green),
                      );
                    }
                    if (siteProvider.sites.isEmpty) {
                      return const Center(child: Text("Aucun site trouvé"));
                    }
                    if (_selectedSite >= 0 && _selectedSite < siteProvider.sites.length) {
                      return _buildSelectedCard(context, siteProvider.sites[_selectedSite]);
                    }
                    return _buildSiteList(siteProvider.sites);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedCard(BuildContext context, SiteModel site) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border(top: BorderSide(color: site.iconColor, width: 4)),
          boxShadow: [
            BoxShadow(
              color: site.iconColor.withValues(alpha: 0.22),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Image or Icon circle
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: site.iconColor.withValues(alpha: 0.12),
                    ),
                    child: site.images.isNotEmpty
                        ? Image.network(
                            site.getFirstImageUrl(),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Icon(site.icon, color: site.iconColor, size: 22),
                          )
                        : Icon(site.icon, color: site.iconColor, size: 22),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        site.nom,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.place, size: 12, color: Colors.grey),
                          Text(
                            site.localisation ?? "Lieu inconnu",
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.people,
                            size: 12,
                            color: Colors.grey,
                          ),
                          Text(
                            'Capacité: ${site.capacite}',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 16),
                    Text(
                      '${site.rating}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              (site.description != null && site.description!.isNotEmpty)
                  ? site.description!
                  : 'Aucune description disponible pour ce site.',
              style: const TextStyle(
                color: Colors.black87,
                fontSize: 13,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              children: site.tags
                  .take(3)
                  .map(
                    (t) => Chip(
                      label: Text(
                        t,
                        style: TextStyle(
                          color: Colors.green[700],
                          fontSize: 11,
                        ),
                      ),
                      backgroundColor: Colors.green[50],
                      side: BorderSide(color: Colors.green[200]!),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: EdgeInsets.zero,
                    ),
                  )
                  .toList(),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 16),
                label: const Text(
                  'Planifier une sortie ici',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green[700],
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CreateOutingPage()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSiteList(List<SiteModel> sites) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Sites à proximité',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: sites.length,
            itemBuilder: (context, i) {
              final site = sites[i];
              return GestureDetector(
                onTap: () => _onSiteTapped(i, sites),
                child: Container(
                  width: 160,
                  margin: const EdgeInsets.only(right: 12, bottom: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border(
                      top: BorderSide(color: site.iconColor, width: 3),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: site.iconColor.withValues(alpha: 0.20),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Image or Icon thumb
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: site.iconColor.withValues(alpha: 0.12),
                          ),
                          child: site.images.isNotEmpty
                              ? Image.network(
                                  site.getFirstImageUrl(),
                                  fit: BoxFit.cover,
                                  loadingBuilder: (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return const Center(
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    );
                                  },
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(site.icon, color: site.iconColor, size: 22),
                                )
                              : Icon(site.icon, color: site.iconColor, size: 22),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        site.nom,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 12),
                          const SizedBox(width: 2),
                          Text(
                            '${site.rating}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${site.prixNuit} DT',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
