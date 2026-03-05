import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
//  Camping Site model for admin
// ─────────────────────────────────────────────
class AdminCampingSite {
  final String id;
  final String name;
  final String location;
  final String description;
  final double rating;
  final int capacity;
  final double pricePerNight;
  final List<String> amenities;
  final String status;

  AdminCampingSite({
    required this.id,
    required this.name,
    required this.location,
    required this.description,
    required this.rating,
    required this.capacity,
    required this.pricePerNight,
    required this.amenities,
    required this.status,
  });
}

// ─────────────────────────────────────────────
//  Admin Sites Page
// ─────────────────────────────────────────────
class AdminSites extends StatefulWidget {
  const AdminSites({super.key});

  @override
  State<AdminSites> createState() => _AdminSitesState();
}

class _AdminSitesState extends State<AdminSites> {
  String _searchQuery = '';
  String _filterStatus = 'Tous';

  final List<AdminCampingSite> _sites = [
    AdminCampingSite(
      id: '1',
      name: 'Parc National Ichkeul',
      location: 'Bizerte, Tunisie',
      description: 'Un site naturel classé UNESCO',
      rating: 4.8,
      capacity: 150,
      pricePerNight: 25.0,
      amenities: ['Eau potable', 'WiFi', 'Restaurant'],
      status: 'Actif',
    ),
    AdminCampingSite(
      id: '2',
      name: 'Jebel Zaghouan',
      location: 'Zaghouan, Tunisie',
      description: 'Randonnée au sommet avec vue panoramique',
      rating: 4.5,
      capacity: 100,
      pricePerNight: 20.0,
      amenities: ['Eau potable', 'Toilettes', 'Parking'],
      status: 'Actif',
    ),
    AdminCampingSite(
      id: '3',
      name: 'Plage de Sidi Ali El Mekki',
      location: 'Ghar el Melh, Tunisie',
      description: 'Plage sauvage avec lagon turquoise',
      rating: 4.7,
      capacity: 200,
      pricePerNight: 30.0,
      amenities: ['Douches', 'Restaurant', 'Boutique'],
      status: 'Actif',
    ),
    AdminCampingSite(
      id: '4',
      name: 'Forêt de Ain Snoussi',
      location: 'Jendouba, Tunisie',
      description: 'Forêt de chênes lièges idéale en famille',
      rating: 4.3,
      capacity: 120,
      pricePerNight: 18.0,
      amenities: ['Pique-nique', 'Sentiers', 'Toilettes'],
      status: 'Maintenance',
    ),
    AdminCampingSite(
      id: '5',
      name: 'Désert de Douz',
      location: 'Kébili, Tunisie',
      description: 'Expérience unique sous les étoiles du Sahara',
      rating: 4.9,
      capacity: 300,
      pricePerNight: 35.0,
      amenities: ['Eau potable', 'WiFi', 'Guides touristiques'],
      status: 'Actif',
    ),
  ];

  List<AdminCampingSite> get _filteredSites {
    return _sites.where((site) {
      final matchSearch = site.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          site.location.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchFilter =
          _filterStatus == 'Tous' || site.status == _filterStatus;
      return matchSearch && matchFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF2E7D32),
        title: const Text('Gestion des Sites'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_location),
            onPressed: () => _showAddSiteDialog(context),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: Theme.of(context).brightness == Brightness.light
                ? [const Color.fromARGB(255, 224, 242, 224), Colors.white]
                : [const Color(0xFF1B5E20), const Color(0xFF121212)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // ─── Search and Filter ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Rechercher un site...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.light
                          ? Colors.white
                          : Colors.grey[900],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        'Tous',
                        'Actif',
                        'Maintenance',
                        'Fermé',
                      ]
                          .map(
                            (status) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(status),
                                selected: _filterStatus == status,
                                onSelected: (_) {
                                  setState(() => _filterStatus = status);
                                },
                                backgroundColor:
                                    Colors.grey[300]?.withOpacity(0.5),
                                selectedColor: const Color(0xFF2E7D32)
                                    .withOpacity(0.7),
                                labelStyle: TextStyle(
                                  color: _filterStatus == status
                                      ? Colors.white
                                      : Colors.black,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),

            // ─── Sites List ───────────────────────────────────────────
            Expanded(
              child: _filteredSites.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.location_off,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Aucun site trouvé',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredSites.length,
                      itemBuilder: (context, index) {
                        final site = _filteredSites[index];
                        return _buildSiteCard(context, site);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSiteCard(BuildContext context, AdminCampingSite site) {
    final statusColor = site.status == 'Actif'
        ? Colors.green
        : site.status == 'Maintenance'
            ? Colors.orange
            : Colors.red;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2E7D32).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.location_on,
                    color: Color(0xFF2E7D32),
                    size: 32,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        site.name,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        site.location,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.star,
                              size: 14, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            '${site.rating}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    site.status,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Icon(Icons.people, size: 16, color: Colors.grey[600]),
                    const SizedBox(height: 4),
                    Text(
                      '${site.capacity} pers.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Column(
                  children: [
                    Icon(Icons.attach_money,
                        size: 16, color: Colors.grey[600]),
                    const SizedBox(height: 4),
                    Text(
                      '${site.pricePerNight}\$/nuit',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Column(
                  children: [
                    Icon(Icons.apps, size: 16, color: Colors.grey[600]),
                    const SizedBox(height: 4),
                    Text(
                      '${site.amenities.length} équipements',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 4,
                children: site.amenities
                    .take(3)
                    .map(
                      (amenity) => Chip(
                        label: Text(amenity),
                        labelStyle:
                            Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 10,
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () =>
                      _showEditSiteDialog(context, site),
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Modifier'),
                ),
                TextButton.icon(
                  onPressed: () => _showDeleteConfirmation(context, site),
                  icon: const Icon(Icons.delete, size: 18),
                  label: const Text('Supprimer'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddSiteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un Site'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Nom du site',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Localisation',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Capacité',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Prix par nuit',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Site ajouté avec succès')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
            ),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  void _showEditSiteDialog(BuildContext context, AdminCampingSite site) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le Site'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: TextEditingController(text: site.name),
                decoration: InputDecoration(
                  labelText: 'Nom du site',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: TextEditingController(text: site.location),
                decoration: InputDecoration(
                  labelText: 'Localisation',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller:
                    TextEditingController(text: site.capacity.toString()),
                decoration: InputDecoration(
                  labelText: 'Capacité',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: TextEditingController(
                    text: site.pricePerNight.toString()),
                decoration: InputDecoration(
                  labelText: 'Prix par nuit',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Site modifié avec succès')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2E7D32),
            ),
            child: const Text('Modifier'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, AdminCampingSite site) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le Site'),
        content: Text('Êtes-vous sûr de vouloir supprimer ${site.name} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Site supprimé')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}
