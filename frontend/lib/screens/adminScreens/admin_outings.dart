import 'package:flutter/material.dart';
import 'package:pfe_app/controllers/outing_controller.dart';
import 'package:pfe_app/core/utils/app_utils.dart';
import 'package:pfe_app/widgets/input/custom_input.dart';
import 'package:pfe_app/widgets/lists/custom_list_item.dart';

// ─────────────────────────────────────────────
//  Modèle Outing pour l'administration
// ─────────────────────────────────────────────
// Définit la classe AdminOuting pour représenter une sortie
class AdminOuting {
  // Identifiant de la sortie
  final String id;
  // Titre de la sortie
  final String title;
  // Site de la sortie
  final String site;
  // Date de début
  final DateTime startDate;
  // Date de fin
  final DateTime endDate;
  // Nombre de participants
  final int participants;
  // Capacité maximale
  final int maxParticipants;
  // Prix de la sortie
  final double price;
  // Statut de la sortie
  final String status;
  // Organisateur
  final String organizer;

  // Constructeur de AdminOuting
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

  // Factory pour créer AdminOuting depuis JSON
  factory AdminOuting.fromJson(Map<String, dynamic> json) {
    // Retourne une instance de AdminOuting
    return AdminOuting(
      id: json['id'].toString(),
      title: json['titre'],
      site: json['site_nom'] ?? 'Site inconnu',
      startDate: json['date_debut'] != null
          ? DateTime.parse(json['date_debut'])
          : DateTime.now(),
      endDate: json['date_fin'] != null
          ? DateTime.parse(json['date_fin'])
          : DateTime.now(),
      participants: json['participants'] ?? 0,
      maxParticipants: json['max_participants'] ?? 0,
      price: double.tryParse(json['prix'].toString()) ?? 0.0,
      status: json['status'] == 'confirmé'
          ? 'Confirmé'
          : (json['status'] == 'en attente'
                ? 'En attente'
                : (json['status'] == 'complet' ? 'Complet' : 'Annulé')),
      organizer: json['organisateur_nom'] ?? 'Admin',
    );
  }
}

// ─────────────────────────────────────────────
//  Page Admin Outings
// ─────────────────────────────────────────────
// Définit la classe AdminOutings comme un widget avec état
class AdminOutings extends StatefulWidget {
  // Constructeur constant
  const AdminOutings({super.key});

  // Surcharge createState
  @override
  State<AdminOutings> createState() => _AdminOutingsState();
}

// Définit l'état privé de AdminOutings
class _AdminOutingsState extends State<AdminOutings> {
  // Requête de recherche
  String _searchQuery = '';
  // Filtre de statut
  String _filterStatus = 'Tous';

  // Liste des sorties
  final List<AdminOuting> _outings = [];
  // Indicateur de chargement
  bool _isLoading = true;

  // Surcharge initState
  @override
  void initState() {
    // Appelle initState de la classe parente
    super.initState();
    // Récupère les sorties
    _fetchOutings();
  }

  // Méthode asynchrone pour récupérer les sorties
  Future<void> _fetchOutings() async {
    setState(() => _isLoading = true);
    try {
      final outings = await OutingController.instance.getAllOutings();
      setState(() {
        _outings.clear();
        _outings.addAll(
          outings.map(
            (o) => AdminOuting(
              id: o.id.toString(),
              title: o.titre,
              site: o.lieu ?? 'Site inconnu',
              startDate: o.dateDebut ?? DateTime.now(),
              endDate: o.dateFin ?? DateTime.now(),
              participants: 0,
              maxParticipants: o.nombreMax ?? 0,
              price: 0.0,
              status: o.statut == 'confirmé'
                  ? 'Confirmé'
                  : o.statut == 'en attente'
                  ? 'En attente'
                  : o.statut == 'complet'
                  ? 'Complet'
                  : 'Annulé',
              organizer: o.organisateurNom ?? 'Admin',
            ),
          ),
        );
      });
    } catch (e) {
      debugPrint('Error fetching outings: \$e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // Méthode asynchrone pour supprimer une sortie
  Future<void> _deleteOuting(String id) async {
    final confirmed = await AppUtils.showConfirmDialog(
      context,
      title: 'Supprimer la sortie',
      message: 'Cette action est irréversible. Confirmer ?',
      confirmText: 'Supprimer',
    );
    if (confirmed != true) return;
    try {
      final ok = await OutingController.instance.deleteOuting(
        int.tryParse(id) ?? 0,
      );
      if (ok) {
        _fetchOutings();
        AppUtils.showSnackBar(context, 'Sortie supprimée');
      } else {
        AppUtils.showSnackBar(context, 'Erreur suppression', isError: true);
      }
    } catch (e) {
      debugPrint('Error deleting outing: \$e');
    }
  }

  // Getter pour les sorties filtrées
  List<AdminOuting> get _filteredOutings {
    // Retourne les sorties filtrées
    return _outings.where((outing) {
      // Vérifie la recherche
      final matchSearch =
          outing.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          outing.site.toLowerCase().contains(_searchQuery.toLowerCase());
      // Vérifie le filtre
      final matchFilter =
          _filterStatus == 'Tous' || outing.status == _filterStatus;
      // Retourne si correspond
      return matchSearch && matchFilter;
    }).toList();
  }

  // Délègue le formattage à AppUtils
  String _formatDate(DateTime date) => AppUtils.formatDateShort(date);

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
        title: const Text('Gestion des Sorties'),
        // Bouton retour
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        // Actions
        actions: [
          // Bouton ajouter
          IconButton(
            icon: const Icon(Icons.event_note),
            onPressed: () => _showAddOutingDialog(context),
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
                    hintText: 'Rechercher une sortie...',
                    onChanged: (value) => setState(() => _searchQuery = value),
                    onClear: () => setState(() => _searchQuery = ''),
                  ),
                  const SizedBox(height: 12),
                  // Filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children:
                          [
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

            // ─── Outings List ───────────────────────────────────────
            // Élément étendu
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredOutings.isEmpty
                  ? const AppEmptyState(
                      icon: Icons.event_busy_rounded,
                      title: 'Aucune sortie trouvée',
                      subtitle: 'Modifiez la recherche ou ajoutez une sortie.',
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

  // Méthode pour construire la carte sortie
  Widget _buildOutingCard(BuildContext context, AdminOuting outing) {
    // Couleur du statut
    final statusColor = outing.status == 'Confirmé'
        ? Colors.green
        : outing.status == 'En attente'
        ? Colors.orange
        : outing.status == 'Complet'
        ? Colors.blue
        : Colors.red;

    // Pourcentage d'occupation
    final occupancyPercentage =
        (outing.participants / outing.maxParticipants * 100).toStringAsFixed(0);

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
                    Icons.calendar_today,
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
                      // Titre
                      Text(
                        outing.title,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      // Site
                      Text(
                        outing.site,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      // Espace
                      const SizedBox(height: 4),
                      // Dates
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
            // Séparateur
            const Divider(height: 16),
            // Row pour statistiques
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // Colonne participants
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
                // Colonne prix
                Column(
                  children: [
                    Icon(Icons.attach_money, size: 16, color: Colors.grey[600]),
                    const SizedBox(height: 4),
                    Text(
                      '${outing.price}\$',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                // Colonne pourcentage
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
                // Colonne organisateur
                Column(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 16,
                      color: Colors.grey[600],
                    ),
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
            // Espace
            const SizedBox(height: 12),
            // Barre de progression
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: outing.participants / outing.maxParticipants,
                minHeight: 6,
                backgroundColor: Colors.grey[300],
                valueColor: AlwaysStoppedAnimation<Color>(
                  statusColor.withOpacity(0.7),
                ),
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
                  onPressed: () => _showEditOutingDialog(context, outing),
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Modifier'),
                ),
                // Bouton supprimer
                TextButton.icon(
                  onPressed: () => _showDeleteConfirmation(context, outing),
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

  // Méthode pour afficher le dialogue d'ajout de sortie
  void _showAddOutingDialog(BuildContext context) {
    // Contrôleurs pour les champs
    final titreController = TextEditingController();
    final siteController = TextEditingController();
    final dateDebutController = TextEditingController();
    final dateFinController = TextEditingController();
    final heureController = TextEditingController();
    final capaciteController = TextEditingController();
    final prixController = TextEditingController();
    final descriptionController = TextEditingController();
    String statusSelected = 'en attente';

    // Afficher le dialogue
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          // Titre du dialogue
          title: const Text('Ajouter une Sortie'),
          // Contenu défilable
          content: SingleChildScrollView(
            child: Column(
              // Taille minimale
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  controller: titreController,
                  label: 'Titre de la sortie *',
                  hintText: 'Ex: Randonnée en montagne',
                  prefixIcon: Icons.event,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: siteController,
                  label: 'Site *',
                  hintText: 'Nom du site de camping',
                  prefixIcon: Icons.location_on,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: dateDebutController,
                  label: 'Date de début * (YYYY-MM-DD)',
                  hintText: '2025-06-01',
                  prefixIcon: Icons.calendar_today,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: dateFinController,
                  label: 'Date de fin (YYYY-MM-DD)',
                  hintText: '2025-06-05',
                  prefixIcon: Icons.calendar_month,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: heureController,
                  label: 'Heure (HH:MM)',
                  hintText: '08:00',
                  prefixIcon: Icons.access_time,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: capaciteController,
                  label: 'Capacité maximum *',
                  hintText: '20',
                  prefixIcon: Icons.people,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: prixController,
                  label: 'Prix',
                  hintText: '150.00',
                  prefixIcon: Icons.attach_money,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: descriptionController,
                  label: 'Description',
                  hintText: 'Détails de la sortie...',
                  prefixIcon: Icons.description,
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: statusSelected,
                  decoration: InputDecoration(
                    labelText: 'Statut',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: ['en attente', 'confirmé', 'complet', 'annulé']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) =>
                      setState(() => statusSelected = v ?? 'en attente'),
                ),
              ],
            ),
          ),
          // Actions
          actions: [
            // Bouton annuler
            TextButton(
              onPressed: () {
                titreController.dispose();
                siteController.dispose();
                dateDebutController.dispose();
                dateFinController.dispose();
                heureController.dispose();
                capaciteController.dispose();
                prixController.dispose();
                descriptionController.dispose();
                Navigator.pop(context);
              },
              child: const Text('Annuler'),
            ),
            // Bouton ajouter
            ElevatedButton(
              onPressed: () async {
                // Valider les champs obligatoires
                if (titreController.text.isEmpty ||
                    siteController.text.isEmpty ||
                    dateDebutController.text.isEmpty ||
                    capaciteController.text.isEmpty) {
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
                  final newOuting = {
                    'titre': titreController.text,
                    'site_nom': siteController.text,
                    'date_debut': dateDebutController.text,
                    'date_fin': dateFinController.text.isNotEmpty
                        ? dateFinController.text
                        : dateDebutController.text,
                    'heure': heureController.text,
                    'max_participants': int.parse(capaciteController.text),
                    'participants': 0,
                    'prix': double.tryParse(prixController.text) ?? 0.0,
                    'status': statusSelected,
                    'description': descriptionController.text,
                    'organisateur_id':
                        1, // À remplacer par l'ID de l'utilisateur connecté
                  };

                  final ok = await OutingController.instance.createOuting(
                    newOuting,
                  );
                  if (ok) {
                    Navigator.pop(context);
                    _fetchOutings();
                    AppUtils.showSnackBar(
                      context,
                      'Sortie ajoutée avec succès',
                    );
                  } else {
                    AppUtils.showSnackBar(
                      context,
                      'Erreur lors de l\'ajout de la sortie',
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

  // Méthode pour afficher le dialogue de modification de sortie
  void _showEditOutingDialog(BuildContext context, AdminOuting outing) {
    // Contrôleurs pour les champs avec valeurs initiales
    final titreController = TextEditingController(text: outing.title);
    final siteController = TextEditingController(text: outing.site);
    final dateDebutController = TextEditingController(
      text: _formatDate(outing.startDate),
    );
    final dateFinController = TextEditingController(
      text: _formatDate(outing.endDate),
    );
    final heureController = TextEditingController();
    final capaciteController = TextEditingController(
      text: outing.maxParticipants.toString(),
    );
    final prixController = TextEditingController(text: outing.price.toString());
    final descriptionController = TextEditingController();
    String statusSelected = outing.status.toLowerCase();

    // Afficher le dialogue
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          // Titre du dialogue
          title: const Text('Modifier la Sortie'),
          // Contenu défilable
          content: SingleChildScrollView(
            child: Column(
              // Taille minimale
              mainAxisSize: MainAxisSize.min,
              children: [
                // Champ titre avec valeur initiale
                TextField(
                  controller: titreController,
                  decoration: InputDecoration(
                    labelText: 'Titre de la sortie',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ site avec valeur initiale
                TextField(
                  controller: siteController,
                  decoration: InputDecoration(
                    labelText: 'Site',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ date début
                TextField(
                  controller: dateDebutController,
                  decoration: InputDecoration(
                    labelText: 'Date de début (DD/MM/YYYY)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ date fin
                TextField(
                  controller: dateFinController,
                  decoration: InputDecoration(
                    labelText: 'Date de fin (DD/MM/YYYY)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ capacité avec valeur initiale
                TextField(
                  controller: capaciteController,
                  decoration: InputDecoration(
                    labelText: 'Capacité maximum',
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
                    labelText: 'Prix',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
                // Espace
                const SizedBox(height: 12),
                // Sélecteur de statut
                DropdownButton<String>(
                  value: statusSelected,
                  isExpanded: true,
                  items: ['en attente', 'confirmé', 'complet', 'annulé']
                      .map(
                        (status) => DropdownMenuItem(
                          value: status,
                          child: Text(status),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    setState(
                      () =>
                          statusSelected = value ?? outing.status.toLowerCase(),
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
                titreController.dispose();
                siteController.dispose();
                dateDebutController.dispose();
                dateFinController.dispose();
                heureController.dispose();
                capaciteController.dispose();
                prixController.dispose();
                descriptionController.dispose();
                Navigator.pop(context);
              },
              child: const Text('Annuler'),
            ),
            // Bouton modifier
            ElevatedButton(
              onPressed: () async {
                // Valider les champs obligatoires
                if (titreController.text.isEmpty ||
                    siteController.text.isEmpty ||
                    dateDebutController.text.isEmpty ||
                    capaciteController.text.isEmpty) {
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
                  final updatedOuting = {
                    'titre': titreController.text,
                    'site_nom': siteController.text,
                    'date_debut': dateDebutController.text,
                    'date_fin': dateFinController.text,
                    'heure': heureController.text,
                    'max_participants': int.parse(capaciteController.text),
                    'participants': outing.participants,
                    'prix': double.tryParse(prixController.text) ?? 0.0,
                    'status': statusSelected,
                    'organisateur_id': outing.organizer.isNotEmpty ? 1 : 1,
                  };

                  final ok = await OutingController.instance.updateOuting(
                    int.tryParse(outing.id) ?? 0,
                    updatedOuting,
                  );
                  if (ok) {
                    Navigator.pop(context);
                    _fetchOutings();
                    AppUtils.showSnackBar(
                      context,
                      'Sortie modifiée avec succès',
                    );
                  } else {
                    AppUtils.showSnackBar(
                      context,
                      'Erreur lors de la modification',
                      isError: true,
                    );
                  }
                } catch (e) {
                  AppUtils.showSnackBar(context, 'Erreur: $e', isError: true);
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
  void _showDeleteConfirmation(BuildContext context, AdminOuting outing) {
    // Afficher le dialogue
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        // Titre du dialogue
        title: const Text('Supprimer la Sortie'),
        // Contenu avec message de confirmation
        content: Text('Êtes-vous sûr de vouloir supprimer "${outing.title}" ?'),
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
              _deleteOuting(outing.id);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('Sortie supprimée')));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}
