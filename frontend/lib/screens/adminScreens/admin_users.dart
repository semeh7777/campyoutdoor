import 'package:flutter/material.dart';
import 'package:pfe_app/services/api_service.dart';
import 'package:pfe_app/core/utils/app_utils.dart';
import 'package:pfe_app/widgets/input/custom_input.dart';
import 'package:pfe_app/widgets/lists/custom_list_item.dart';
import 'dart:convert';

// ─────────────────────────────────────────────
//  Modèle User pour l'administration
// ─────────────────────────────────────────────
// Définit la classe User pour représenter un utilisateur
class User {
  // Identifiant de l'utilisateur
  final String id;
  // Nom de l'utilisateur
  final String name;
  // Email de l'utilisateur
  final String email;
  // Téléphone de l'utilisateur
  final String phone;
  // Statut de l'utilisateur
  final String status;
  // Date d'inscription
  final DateTime joinedDate;

  // Constructeur de User
  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.status,
    required this.joinedDate,
  });

  // Factory pour créer User depuis JSON
  factory User.fromJson(Map<String, dynamic> json) {
    // Retourne une instance de User
    return User(
      id: json['id'].toString(),
      name: json['nom'],
      email: json['email'],
      phone: json['telephone'] ?? '',
      status: json['status'] == 'actif'
          ? 'Actif'
          : (json['status'] == 'suspendu' ? 'Suspendu' : 'Inactif'),
      joinedDate: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }
}

// ─────────────────────────────────────────────
//  Page Admin Users
// ─────────────────────────────────────────────
// Définit la classe AdminUsers comme un widget avec état
class AdminUsers extends StatefulWidget {
  // Constructeur constant
  const AdminUsers({super.key});

  // Surcharge createState
  @override
  State<AdminUsers> createState() => _AdminUsersState();
}

// Définit l'état privé de AdminUsers
class _AdminUsersState extends State<AdminUsers> {
  // Requête de recherche
  String _searchQuery = '';
  // Filtre de statut
  String _filterStatus = 'Tous';

  // Liste des utilisateurs
  final List<User> _users = [];
  // Indicateur de chargement
  bool _isLoading = true;

  // Surcharge initState
  @override
  void initState() {
    // Appelle initState de la classe parente
    super.initState();
    // Récupère les utilisateurs
    _fetchUsers();
  }

  // Méthode asynchrone pour récupérer les utilisateurs
  Future<void> _fetchUsers() async {
    // Définit le chargement à true
    setState(() => _isLoading = true);
    // Essaie d'exécuter
    try {
      // Fait une requête GET
      final response = await ApiService.get('/users');
      // Si succès
      if (response.statusCode == 200) {
        // Décode les données JSON
        final List<dynamic> data = jsonDecode(response.body);
        // Met à jour l'état
        setState(() {
          // Vide la liste
          _users.clear();
          // Ajoute les utilisateurs
          _users.addAll(data.map((json) => User.fromJson(json)));
        });
      }
      // Capture les erreurs
    } catch (e) {
      // Log l'erreur
      print('Error fetching users: $e');
      // Toujours exécuté
    } finally {
      // Définit le chargement à false
      setState(() => _isLoading = false);
    }
  }

  // Méthode asynchrone pour supprimer un utilisateur
  Future<void> _deleteUser(String id) async {
    final confirmed = await AppUtils.showConfirmDialog(
      context,
      title: 'Supprimer l\'utilisateur',
      message: 'Cette action est irréversible. Confirmer la suppression ?',
      confirmText: 'Supprimer',
      cancelText: 'Annuler',
    );
    if (confirmed != true) return;
    try {
      final response = await ApiService.delete('/users/\$id');
      if (response.statusCode == 200) {
        _fetchUsers();
        AppUtils.showSnackBar(context, 'Utilisateur supprimé');
      } else {
        AppUtils.showSnackBar(
          context,
          'Erreur lors de la suppression',
          isError: true,
        );
      }
    } catch (e) {
      debugPrint('Error deleting user: \$e');
    }
  }

  // Getter pour les utilisateurs filtrés
  List<User> get _filteredUsers {
    // Retourne les utilisateurs filtrés
    return _users.where((user) {
      // Vérifie la recherche
      final matchSearch =
          user.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          user.email.toLowerCase().contains(_searchQuery.toLowerCase());
      // Vérifie le filtre
      final matchFilter =
          _filterStatus == 'Tous' || user.status == _filterStatus;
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
        title: const Text('Gestion des Utilisateurs'),
        // Bouton retour
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        // Actions
        actions: [
          // Bouton ajouter
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showAddUserDialog(context),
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
                    hintText: 'Rechercher un utilisateur...',
                    onChanged: (value) => setState(() => _searchQuery = value),
                    onClear: () => setState(() => _searchQuery = ''),
                  ),
                  const SizedBox(height: 12),
                  // Filter chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ['Tous', 'Actif', 'Inactif', 'Suspendu']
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

            // ─── Users List ───────────────────────────────────────────
            // Élément étendu
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _filteredUsers.isEmpty
                  ? const AppEmptyState(
                      icon: Icons.person_off_rounded,
                      title: 'Aucun utilisateur trouvé',
                      subtitle:
                          'Modifiez la recherche ou ajoutez un utilisateur.',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _filteredUsers.length,
                      itemBuilder: (context, index) {
                        final user = _filteredUsers[index];
                        return _buildUserCard(context, user);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // Méthode pour construire la carte utilisateur
  Widget _buildUserCard(BuildContext context, User user) {
    // Couleur du statut
    final statusColor = user.status == 'Actif'
        ? Colors.green
        : user.status == 'Inactif'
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
            // Row pour avatar et info
            Row(
              children: [
                // Avatar
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFF2E7D32).withOpacity(0.2),
                  child: Text(
                    user.name.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                    ),
                  ),
                ),
                // Espace
                const SizedBox(width: 12),
                // Élément étendu
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Nom
                      Text(
                        user.name,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      // Email
                      Text(
                        user.email,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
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
                    user.status,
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
            // Row pour actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Colonne téléphone
                Column(
                  children: [
                    Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                    const SizedBox(height: 4),
                    Text(
                      user.phone,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                // Colonne date
                Column(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 16,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${user.joinedDate.day}/${user.joinedDate.month}/${user.joinedDate.year}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
            // Espace
            const SizedBox(height: 12),
            // Row pour boutons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Bouton modifier
                TextButton.icon(
                  onPressed: () => _showEditUserDialog(context, user),
                  icon: const Icon(Icons.edit, size: 18),
                  label: const Text('Modifier'),
                ),
                // Bouton supprimer
                TextButton.icon(
                  onPressed: () => _showDeleteConfirmation(context, user),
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
  void _showAddUserDialog(BuildContext context) {
    // Contrôleurs pour les champs
    final nomController = TextEditingController();
    final emailController = TextEditingController();
    final telephoneController = TextEditingController();
    String statusSelected = 'Actif';
    String roleSelected = 'user';

    // Affiche un dialogue
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          // Titre
          title: const Text('Ajouter un Utilisateur'),
          // Contenu
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(
                  controller: nomController,
                  label: 'Nom complet *',
                  hintText: 'Nom de l\'utilisateur',
                  prefixIcon: Icons.person,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: emailController,
                  label: 'Email *',
                  hintText: 'exemple@gmail.com',
                  prefixIcon: Icons.email,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: telephoneController,
                  label: 'Téléphone',
                  hintText: '+213 ...',
                  prefixIcon: Icons.phone,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: roleSelected,
                  decoration: InputDecoration(
                    labelText: 'Rôle',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: ['user', 'admin']
                      .map(
                        (role) =>
                            DropdownMenuItem(value: role, child: Text(role)),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => roleSelected = value ?? 'user'),
                ),
                // Espace
                const SizedBox(height: 12),

                // Sélecteur de statut
              ],
            ),
          ),
          // Actions
          actions: [
            // Bouton annuler
            TextButton(
              onPressed: () {
                nomController.dispose();
                emailController.dispose();
                telephoneController.dispose();
                Navigator.pop(context);
              },
              child: const Text('Annuler'),
            ),
            // Bouton ajouter
            ElevatedButton(
              onPressed: () async {
                // Valider les champs obligatoires
                if (nomController.text.isEmpty ||
                    emailController.text.isEmpty) {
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
                  final newUser = {
                    'nom': nomController.text,
                    'email': emailController.text,
                    'telephone': telephoneController.text,
                    'role': roleSelected,
                    'status': statusSelected.toLowerCase() == 'actif'
                        ? 'actif'
                        : (statusSelected.toLowerCase() == 'suspendu'
                              ? 'suspendu'
                              : 'inactif'),
                  };

                  // Faire la requête POST
                  final response = await ApiService.post('/users', newUser);

                  if (response.statusCode == 201) {
                    // Disposer les contrôleurs
                    nomController.dispose();
                    emailController.dispose();
                    telephoneController.dispose();

                    // Fermer le dialogue
                    Navigator.pop(context);

                    // Recharger les utilisateurs
                    _fetchUsers();

                    // Afficher un message de succès
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Utilisateur ajouté avec succès'),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Erreur lors de l\'ajout de l\'utilisateur',
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  print('Error adding user: $e');
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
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
  void _showEditUserDialog(BuildContext context, User user) {
    // Contrôleurs pour les champs avec valeurs initiales
    final nomController = TextEditingController(text: user.name);
    final emailController = TextEditingController(text: user.email);
    final telephoneController = TextEditingController(text: user.phone);
    String statusSelected = user.status;

    // Affiche un dialogue
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          // Titre
          title: const Text('Modifier l\'Utilisateur'),
          // Contenu
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Champ nom
                TextField(
                  controller: nomController,
                  decoration: InputDecoration(
                    labelText: 'Nom',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ email
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.emailAddress,
                ),
                // Espace
                const SizedBox(height: 12),
                // Champ téléphone
                TextField(
                  controller: telephoneController,
                  decoration: InputDecoration(
                    labelText: 'Téléphone',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                // Espace
                const SizedBox(height: 12),

                // Sélecteur de statut
              ],
            ),
          ),
          // Actions
          actions: [
            // Bouton annuler
            TextButton(
              onPressed: () {
                nomController.dispose();
                emailController.dispose();
                telephoneController.dispose();
                Navigator.pop(context);
              },
              child: const Text('Annuler'),
            ),
            // Bouton modifier
            ElevatedButton(
              onPressed: () async {
                // Valider les champs obligatoires
                if (nomController.text.isEmpty ||
                    emailController.text.isEmpty) {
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
                  final updatedUser = {
                    'nom': nomController.text,
                    'email': emailController.text,
                    'telephone': telephoneController.text,
                    'status': statusSelected.toLowerCase() == 'actif'
                        ? 'actif'
                        : (statusSelected.toLowerCase() == 'suspendu'
                              ? 'suspendu'
                              : 'inactif'),
                  };

                  // Faire la requête PUT
                  final response = await ApiService.put(
                    '/users/${user.id}',
                    updatedUser,
                  );

                  if (response.statusCode == 200) {
                    // Disposer les contrôleurs
                    nomController.dispose();
                    emailController.dispose();
                    telephoneController.dispose();

                    // Fermer le dialogue
                    Navigator.pop(context);

                    // Recharger les utilisateurs
                    _fetchUsers();

                    // Afficher un message de succès
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Utilisateur modifié avec succès'),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Erreur lors de la modification de l\'utilisateur',
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  print('Error updating user: $e');
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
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
  void _showDeleteConfirmation(BuildContext context, User user) {
    // Affiche un dialogue
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        // Titre
        title: const Text('Supprimer l\'Utilisateur'),
        // Contenu
        content: Text('Êtes-vous sûr de vouloir supprimer ${user.name} ?'),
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
              _deleteUser(user.id);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Utilisateur supprimé')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }
}
