import 'package:flutter/material.dart';
import 'package:pfe_app/services/api_service.dart';
import 'dart:convert';

// ─────────────────────────────────────────────
//  Outing model for admin
// ─────────────────────────────────────────────
class AdminOuting {
  final String id;
  final String title;
  final String site;
  final DateTime startDate;
  final DateTime endDate;
  final int participants;
  final int maxParticipants;
  final double price;
  final String status;
  final String organizer;

  AdminOuting({
    required this.id,
    required this.title,
    required this.site,
    required this.startDate,
    required this.endDate,
    required this.participants,
    required this.maxParticipants,
    required this.price,
    required this.status,
    required this.organizer,
  });

  factory AdminOuting.fromJson(Map<String, dynamic> json) {
    return AdminOuting(
      id: json['id'].toString(),
      title: json['titre'],
      site: json['site_nom'] ?? 'Site inconnu',
      startDate: json['date_debut'] != null ? DateTime.parse(json['date_debut']) : DateTime.now(),
      endDate: json['date_fin'] != null ? DateTime.parse(json['date_fin']) : DateTime.now(),
      participants: json['participants'] ?? 0,
      maxParticipants: json['max_participants'] ?? 0,
      price: double.tryParse(json['prix'].toString()) ?? 0.0,
      status: json['status'] == 'confirmé' ? 'Confirmé' : (json['status'] == 'en attente' ? 'En attente' : (json['status'] == 'complet' ? 'Complet' : 'Annulé')),
      organizer: json['organisateur_nom'] ?? 'Admin',
    );
  }
}

// ─────────────────────────────────────────────
//  Admin Outings Page
// ─────────────────────────────────────────────
class AdminOutings extends StatefulWidget {
  const AdminOutings({super.key});

  @override
  State<AdminOutings> createState() => _AdminOutingsState();
}

class _AdminOutingsState extends State<AdminOutings> {
  String _searchQuery = '';
  String _filterStatus = 'Tous';

  final List<AdminOuting> _outings = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchOutings();
  }

  Future<void> _fetchOutings() async {
    setState(() => _isLoading = true);
    try {
      final response = await ApiService.get('/sorties');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _outings.clear();
          _outings.addAll(data.map((json) => AdminOuting.fromJson(json)));
        });
      }
    } catch (e) {
      print('Error fetching outings: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteOuting(String id) async {
    try {
      final response = await ApiService.delete('/sorties/$id');
      if (response.statusCode == 200) {
        _fetchOutings();
      }
    } catch (e) {
      print('Error deleting outing: $e');
    }
  }

  List<AdminOuting> get _filteredOutings {
    return _outings.where((outing) {
      final matchSearch = outing.title
              .toLowerCase()
              .contains(_searchQuery.toLowerCase()) ||
          outing.site.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchFilter =
          _filterStatus == 'Tous' || outing.status == _filterStatus;
      return matchSearch && matchFilter;
    }).toList();
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF2E7D32),
        title: const Text('Gestion des Sorties'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.event_note),
            onPressed: () => _showAddOutingDialog(context),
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
                      hintText: 'Rechercher une sortie...',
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
                        'Confirmé',
                        'En attente',
                        'Complet',
                        'Annulé',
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

            // ─── Outings List ───────────────────────────────────────
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredOutings.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.event_busy,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Aucune sortie trouvée',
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
                      itemCount: _filteredOutings.length,
                      itemBuilder: (context, index) {
                        final outing = _filteredOutings[index];
                        return _buildOutingCard(context, outing);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOutingCard(BuildContext context, AdminOuting outing) {
    final statusColor = outing.status == 'Confirmé'
        ? Colors.green
        : outing.status == 'En attente'
            ? Colors.orange
            : outing.status == 'Complet'
                ? Colors.blue
                : Colors.red;

    final occupancyPercentage =
        (outing.participants / outing.maxParticipants * 100).toStringAsFixed(0);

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
                    Icons.calendar_today,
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
                        outing.title,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        outing.site,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_formatDate(outing.startDate)} au ${_formatDate(outing.endDate)}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                          color: Colors.grey[700],
                        ),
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
                    outing.status,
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
                      '${outing.participants}/${outing.maxParticipants}',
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
                      '${outing.price}\$',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Column(
                  children: [
                    Icon(Icons.percent, size: 16, color: Colors.grey[600]),
                    const SizedBox(height: 4),
                    Text(
                      '$occupancyPercentage%',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Column(
                  children: [
                    Icon(Icons.person_outline,
                        size: 16, color: Colors.grey[600]),
                    const SizedBox(height: 4),
                    Text(
                      outing.organizer,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: outing.participants / outing.maxParticipants,
                minHeight: 6,
                backgroundColor: Colors.grey[300],
                valueColor:
                    AlwaysStoppedAnimation<Color>(statusColor.withOpacity(0.7)),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () =>
                      _showEditOutingDialog(context, outing),
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Modifier'),
                ),
                TextButton.icon(
                  onPressed: () => _showDeleteConfirmation(context, outing),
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

  void _showAddOutingDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter une Sortie'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'Titre de la sortie',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Site',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Date de début',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Capacité maximum',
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
                const SnackBar(content: Text('Sortie ajoutée avec succès')),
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

  void _showEditOutingDialog(BuildContext context, AdminOuting outing) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier la Sortie'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: TextEditingController(text: outing.title),
                decoration: InputDecoration(
                  labelText: 'Titre de la sortie',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: TextEditingController(text: outing.site),
                decoration: InputDecoration(
                  labelText: 'Site',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: TextEditingController(
                    text: outing.maxParticipants.toString()),
                decoration: InputDecoration(
                  labelText: 'Capacité maximum',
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
                const SnackBar(content: Text('Sortie modifiée avec succès')),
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

  void _showDeleteConfirmation(BuildContext context, AdminOuting outing) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer la Sortie'),
        content: Text('Êtes-vous sûr de vouloir supprimer "${outing.title}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteOuting(outing.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Sortie supprimée')),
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
