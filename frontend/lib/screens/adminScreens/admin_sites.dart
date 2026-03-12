import 'package:flutter/material.dart';
import 'package:pfe_app/controllers/site_controller.dart';
import 'package:pfe_app/core/utils/app_utils.dart';
import 'package:pfe_app/widgets/input/custom_input.dart';
import 'package:pfe_app/widgets/lists/custom_list_item.dart';
import 'dart:convert';

// ─────────────────────────────────────────────
//  Modèle Camping Site pour l'administration
// ─────────────────────────────────────────────
// Définit la classe AdminCampingSite pour représenter un site de camping
class AdminCampingSite {
  // Identifiant du site
  final String id;
  // Nom du site
  final String name;
  // Localisation du site
  final String location;
  // Description du site
  final String description;
  // Note du site
  final double rating;
  // Capacité du site
  final int capacity;
  // Prix par nuit
  final double pricePerNight;
  // Équipements du site
  final List<String> amenities;
  // Statut du site
  final String status;

  // Constructeur de AdminCampingSite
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

  // Factory pour créer AdminCampingSite depuis JSON
  factory AdminCampingSite.fromJson(Map<String, dynamic> json) {
    // Initialise la liste des équipements
    List<String> amenitiesList = [];
    // Si équipements existe
    if (json['equipements'] != null) {
      // Si c'est une chaîne
      if (json['equipements'] is String) {
        // Décode la chaîne JSON
        amenitiesList = List<String>.from(jsonDecode(json['equipements']));
      } else {
        // Sinon, convertit directement
        amenitiesList = List<String>.from(json['equipements']);
      }
    }
    // Retourne une instance
    return AdminCampingSite(
      id: json['id'].toString(),
      name: json['nom'],
      location: json['localisation'],
      description: json['description'] ?? '',
      rating: double.tryParse(json['rating'].toString()) ?? 0.0,
      capacity: json['capacite'] ?? 0,
      pricePerNight: double.tryParse(json['prix_nuit'].toString()) ?? 0.0,
      amenities: amenitiesList,
      status: json['status'] == 'actif'
          ? 'Actif'
          : (json['status'] == 'maintenance' ? 'Maintenance' : 'Fermé'),
    );
  }
}

// ─────────────────────────────────────────────
//  Page Admin Sites
// ─────────────────────────────────────────────
// Définit la classe AdminSites comme un widget avec état
class AdminSites extends StatefulWidget {
  // Constructeur constant
  const AdminSites({super.key});

  // Surcharge createState
  @override
  State<AdminSites> createState() => _AdminSitesState();
}

// Définit l'état privé de AdminSites
class _AdminSitesState extends State<AdminSites> {
  // Requête de recherche
  String _searchQuery = '';
  // Filtre de statut
  String _filterStatus = 'Tous';

  // Liste des sites
  final List<AdminCampingSite> _sites = [];
  // Indicateur de chargement
  bool _isLoading = true;

  // Surcharge initState
  @override
  void initState() {
    // Appelle initState de la classe parente
    super.initState();
    // Récupère les sites
    _fetchSites();
  }

  // Méthode asynchrone pour récupérer les sites
  Future<void> _fetchSites() async {
    setState(() => _isLoading = true);
    try {
      final sites = await SiteController.instance.getAllSites();
      setState(() {
        _sites.clear();
        _sites.addAll(
          sites.map(
            (s) => AdminCampingSite.fromJson({
              'id': s.id,
              'nom': s.nom,
              'localisation': s.localisation ?? '',
              'description': s.description ?? '',
              'rating': 0.0,
              'capacity': int.tryParse(s.capacite ?? '0') ?? 0,
              'prix': double.tryParse(s.prix ?? '0') ?? 0.0,
              'amenities': <String>[],
              'status': 'actif',
            }),
          ),
        );
      });
    } catch (e) {
      debugPrint('Error fetching sites: \$e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Méthode asynchrone pour supprimer un site
  Future<void> _deleteSite(String id) async {
    try {
      final ok = await SiteController.instance.deleteSite(
        int.tryParse(id) ?? 0,
      );
      if (ok) _fetchSites();
    } catch (e) {
      debugPrint('Error deleting site: \$e');
    }
  }

  // Getter pour les sites filtrés
  List<AdminCampingSite> get _filteredSites {
    // Retourne les sites filtrés
    return _sites.where((site) {
      // Vérifie la recherche
      final matchSearch =
          site.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          site.location.toLowerCase().contains(_searchQuery.toLowerCase());
      // Vérifie le filtre
      final matchFilter =
          _filterStatus == 'Tous' || site.status == _filterStatus;
      // Retourne si correspond
      return matchSearch && matchFilter;
    }).toList();
  }

  // Surcharge build
  @override
  Widget build(BuildContext context) {
    // Retourne un Scaffold
    return Scaffold(
      // AppBar
      appBar: AppBar(
        // Élévation
        elevation: 0,
        // Couleur de fond
        backgroundColor: const Color(0xFF2E7D32),
        // Titre
        title: const Text('Gestion des Sites'),
        // Bouton retour
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        // Actions
        actions: [
          // Bouton ajouter
          IconButton(
            icon: const Icon(Icons.add_location),
            onPressed: () => _showAddSiteDialog(context),
          ),
        ],
      ),
      // Corps
      body: Container(
        // Décoration
        decoration: BoxDecoration(
          // Gradient
          gradient: LinearGradient(
            // Couleurs
            colors: Theme.of(context).brightness == Brightness.light
                ? [const Color.fromARGB(255, 224, 242, 224), Colors.white]
                : [const Color(0xFF1B5E20), const Color(0xFF121212)],
            // Début
            begin: Alignment.topCenter,
            // Fin
            end: Alignment.bottomCenter,
          ),
        ),
        // Enfant : Column
        child: Column(
          // Enfants
          children: [
            // ─── Search and Filter ───────────────────────────────────
            // Padding pour recherche et filtre
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Column(
                children: [
                  // Search bar — AppSearchField
                  AppSearchField(
                    controller: TextEditingController(text: _searchQuery),
                    hintText: 'Rechercher un site...',
                    onChanged: (value) => setState(() => _searchQuery = value),
                    onClear: () => setState(() => _searchQuery = ''),
                  ),
                  const SizedBox(height: 12),
                  // Filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['Tous', 'Actif', 'Maintenance', 'Fermé']
                          .map(
                            (status) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: FilterChip(
                                label: Text(status),
                                selected: _filterStatus == status,
                                onSelected: (_) =>
                                    setState(() => _filterStatus = status),
                                selectedColor: const Color(
                                  0xFF2E7D32,
                                ).withOpacity(0.7),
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
            // Élément étendu
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredSites.isEmpty
                  ? const AppEmptyState(
                      icon: Icons.location_off_rounded,
                      title: 'Aucun site trouvé',
                      subtitle: 'Modifiez la recherche ou ajoutez un site.',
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

  // Méthode pour construire la carte site
  Widget _buildSiteCard(BuildContext context, AdminCampingSite site) {
    // Couleur du statut
    final statusColor = site.status == 'Actif'
        ? Colors.green
        : site.status == 'Maintenance'
        ? Colors.orange
        : Colors.red;

    // Retourne une Card
    return Card(
      // Marge
      margin: const EdgeInsets.only(bottom: 12),
      // Élévation
      elevation: 2,
      // Forme
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      // Enfant : Padding
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // Row pour icône et info
            Row(
              children: [
                // Conteneur pour icône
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
                // Espace
                const SizedBox(width: 12),
                // Élément étendu
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nom du site
                      Text(
                        site.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Localisation
                      Text(
                        site.location,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      // Espace
                      const SizedBox(height: 4),
                      // Row pour note
                      Row(
                        children: [
                          Icon(Icons.star, size: 14, color: Colors.amber),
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
                // Conteneur pour statut
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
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
            // Séparateur
            const Divider(height: 16),
            // Row pour statistiques
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Colonne capacité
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
                // Colonne prix
                Column(
                  children: [
                    Icon(Icons.attach_money, size: 16, color: Colors.grey[600]),
                    const SizedBox(height: 4),
                    Text(
                      '${site.pricePerNight}\$/nuit',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                // Colonne équipements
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
            // Espace
            const SizedBox(height: 12),
            // Align pour équipements
            Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: 4,
                children: site.amenities
                    .take(3)
                    .map(
                      (amenity) => Chip(
                        label: Text(amenity),
                        labelStyle: Theme.of(
                          context,
                        ).textTheme.bodySmall?.copyWith(fontSize: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            // Espace
            const SizedBox(height: 12),
            // Row pour boutons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Bouton modifier
                TextButton.icon(
                  onPressed: () => _showEditSiteDialog(context, site),
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Modifier'),
                ),
                // Bouton supprimer
                TextButton.icon(
                  onPressed: () => _showDeleteConfirmation(context, site),
                  icon: const Icon(Icons.delete, size: 18),
                  label: const Text('Supprimer'),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Méthode pour afficher le dialogue d'ajout
  void _showAddSiteDialog(BuildContext context) {
    // Contrôleurs pour les champs
    final nomController = TextEditingController();
    final localisationController = TextEditingController();
    final descriptionController = TextEditingController();
    final capaciteController = TextEditingController();
    final prixController = TextEditingController();
    final ratingController = TextEditingController();
    String statusSelected = 'actif';

    // Affiche un dialogue
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          // Titre
          title: const Text('Ajouter un Site'),
          // Contenu
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Champ nom
                TextField(
                  controller: nomController,
                  decoration: InputDecoration(
                    labelText: 'Nom du site *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ localisation
                TextField(
                  controller: localisationController,
                  decoration: InputDecoration(
                    labelText: 'Localisation *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ description
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  maxLines: 3,
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ capacité
                TextField(
                  controller: capaciteController,
                  decoration: InputDecoration(
                    labelText: 'Capacité *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ prix
                TextField(
                  controller: prixController,
                  decoration: InputDecoration(
                    labelText: 'Prix par nuit *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ rating
                TextField(
                  controller: ratingController,
                  decoration: InputDecoration(
                    labelText: 'Note (0-5)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                // Espace
                const SizedBox(height: 12),
                // Sélecteur de statut
                DropdownButton<String>(
                  value: statusSelected,
                  isExpanded: true,
                  items: ['actif', 'maintenance', 'fermé']
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(() => statusSelected = value ?? 'actif');
                  },
                ),
              ],
            ),
          ),
          // Actions
          actions: [
            // Bouton annuler
            TextButton(
              onPressed: () {
                nomController.dispose();
                localisationController.dispose();
                descriptionController.dispose();
                capaciteController.dispose();
                prixController.dispose();
                ratingController.dispose();
                Navigator.pop(context);
              },
              child: const Text('Annuler'),
            ),
            // Bouton ajouter
            ElevatedButton(
              onPressed: () async {
                // Valider les champs obligatoires
                if (nomController.text.isEmpty ||
                    localisationController.text.isEmpty ||
                    capaciteController.text.isEmpty ||
                    prixController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Veuillez remplir tous les champs obligatoires',
                      ),
                    ),
                  );
                  return;
                }

                try {
                  // Préparer les données
                  final newSite = {
                    'nom': nomController.text,
                    'localisation': localisationController.text,
                    'description': descriptionController.text,
                    'capacite': int.parse(capaciteController.text),
                    'prix_nuit': double.parse(prixController.text),
                    'rating': double.tryParse(ratingController.text) ?? 0.0,
                    'status': statusSelected,
                    'equipements': [],
                  };

                  final ok = await SiteController.instance.createSite(newSite);
                  if (ok) {
                    Navigator.pop(context);
                    _fetchSites();
                    AppUtils.showSnackBar(context, 'Site ajouté avec succès');
                  } else {
                    AppUtils.showSnackBar(
                      context,
                      'Erreur lors de l\'ajout du site',
                      isError: true,
                    );
                  }
                } catch (e) {
                  AppUtils.showSnackBar(context, 'Erreur: \$e', isError: true);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
              ),
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }

  // Méthode pour afficher le dialogue de modification
  void _showEditSiteDialog(BuildContext context, AdminCampingSite site) {
    // Contrôleurs pour les champs avec les valeurs initiales
    final nomController = TextEditingController(text: site.name);
    final localisationController = TextEditingController(text: site.location);
    final descriptionController = TextEditingController(text: site.description);
    final capaciteController = TextEditingController(
      text: site.capacity.toString(),
    );
    final prixController = TextEditingController(
      text: site.pricePerNight.toString(),
    );
    final ratingController = TextEditingController(
      text: site.rating.toString(),
    );
    String statusSelected = site.status.toLowerCase();

    // Affiche un dialogue
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          // Titre
          title: const Text('Modifier le Site'),
          // Contenu
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Champ nom
                TextField(
                  controller: nomController,
                  decoration: InputDecoration(
                    labelText: 'Nom du site',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ localisation
                TextField(
                  controller: localisationController,
                  decoration: InputDecoration(
                    labelText: 'Localisation',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ description
                TextField(
                  controller: descriptionController,
                  decoration: InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  maxLines: 3,
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ capacité
                TextField(
                  controller: capaciteController,
                  decoration: InputDecoration(
                    labelText: 'Capacité',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ prix
                TextField(
                  controller: prixController,
                  decoration: InputDecoration(
                    labelText: 'Prix par nuit',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ rating
                TextField(
                  controller: ratingController,
                  decoration: InputDecoration(
                    labelText: 'Note (0-5)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                ),
                // Espace
                const SizedBox(height: 12),
                // Sélecteur de statut
                DropdownButton<String>(
                  value: statusSelected,
                  isExpanded: true,
                  items: ['actif', 'maintenance', 'fermé']
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(
                      () => statusSelected = value ?? site.status.toLowerCase(),
                    );
                  },
                ),
              ],
            ),
          ),
          // Actions
          actions: [
            // Bouton annuler
            TextButton(
              onPressed: () {
                nomController.dispose();
                localisationController.dispose();
                descriptionController.dispose();
                capaciteController.dispose();
                prixController.dispose();
                ratingController.dispose();
                Navigator.pop(context);
              },
              child: const Text('Annuler'),
            ),
            // Bouton modifier
            ElevatedButton(
              onPressed: () async {
                // Valider les champs obligatoires
                if (nomController.text.isEmpty ||
                    localisationController.text.isEmpty ||
                    capaciteController.text.isEmpty ||
                    prixController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Veuillez remplir tous les champs obligatoires',
                      ),
                    ),
                  );
                  return;
                }

                try {
                  // Préparer les données
                  final updatedSite = {
                    'nom': nomController.text,
                    'localisation': localisationController.text,
                    'description': descriptionController.text,
                    'capacite': int.parse(capaciteController.text),
                    'prix_nuit': double.parse(prixController.text),
                    'rating': double.tryParse(ratingController.text) ?? 0.0,
                    'status': statusSelected,
                    'equipements': site.amenities,
                  };

                  final ok = await SiteController.instance.updateSite(
                    int.tryParse(site.id) ?? 0,
                    updatedSite,
                  );
                  if (ok) {
                    Navigator.pop(context);
                    _fetchSites();
                    AppUtils.showSnackBar(context, 'Site modifié avec succès');
                  } else {
                    AppUtils.showSnackBar(
                      context,
                      'Erreur lors de la modification',
                      isError: true,
                    );
                  }
                } catch (e) {
                  AppUtils.showSnackBar(context, 'Erreur: \$e', isError: true);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
              ),
              child: const Text('Modifier'),
            ),
          ],
        ),
      ),
    );
  }

  // Méthode pour afficher la confirmation de suppression
  void _showDeleteConfirmation(BuildContext context, AdminCampingSite site) {
    // Affiche un dialogue
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        // Titre
        title: const Text('Supprimer le Site'),
        // Contenu
        content: Text('Êtes-vous sûr de vouloir supprimer ${site.name} ?'),
        // Actions
        actions: [
          // Bouton annuler
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          // Bouton supprimer
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteSite(site.id);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Site supprimé')));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}
