import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pfe_app/screens/auth/login_screen.dart';
import 'package:pfe_app/services/api_service.dart';
import 'dart:convert';
import 'package:pfe_app/config/api_config.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:pfe_app/provider/sortie_provider.dart';

// ─── Global dark-mode notifier (single source of truth) ──────────────────────
final themeModeNotifier = ValueNotifier<ThemeMode>(ThemeMode.light);

// ─────────────────────────────────────────────────────────────────────────────
class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  String userName = 'Chargement...';
  String userEmail = '';
  String userRole = '';
  String? userPhotoUrl;
  int _sortiesCount = 0;
  int _photosCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final authProvider = context.read<AuthProvider>();
    final user = authProvider.user;

    if (user == null) return;

    int count = 0;
    try {
      final sorties = context.read<SortieProvider>().sorties;
      if (sorties.isEmpty) {
        await context.read<SortieProvider>().fetchSorties();
      }
      count = context.read<SortieProvider>().sorties
          .where((s) => s.organizerId?.toString() == user.id.toString())
          .length;
    } catch (_) {}

    int photosCount = 0;
    String? photoUrl;
    try {
      final responsePhotos = await ApiService.get(
        '/photos?user_id=${user.id}',
      );
      if (responsePhotos.statusCode == 200) {
        final List<dynamic> photosData = jsonDecode(responsePhotos.body);
        photosCount = photosData.length;
        if (photosData.isNotEmpty) {
          photoUrl = photosData[0]['url'];
        }
      }
    } catch (_) {}

    if (mounted) {
      setState(() {
        userName = user.name;
        userEmail = user.email;
        userRole = user.role;
        userPhotoUrl = photoUrl;
        _sortiesCount = count;
        _photosCount = photosCount;
      });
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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // ── AVATAR ──────────────────────────────────────────────────
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.grey[200],
                        backgroundImage: _getProfileImage(),
                      ),
                    ),
                    // ── Camera button ──────────────────────────────────────
                    GestureDetector(
                      onTap: _showChangePhotoDialog,
                      child: CircleAvatar(
                        radius: 18,
                        backgroundColor: Colors.green[700],
                        child: const Icon(
                          Icons.camera_alt,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Text(
                '$userName - $userRole',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                userEmail,
                style: const TextStyle(
                  color: Color.fromARGB(255, 255, 255, 255),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 30),

              // ── STATS ────────────────────────────────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatItem('Sorties', '$_sortiesCount'),
                  _buildStatItem('Photos', '$_photosCount'),
                  _buildStatItem('Amis', '0'),
                ],
              ),
              const SizedBox(height: 30),

              // ── MENU ─────────────────────────────────────────────────────
              _buildMenuCard(context, [
                _buildMenuItem(
                  context,
                  Icons.history_rounded,
                  'Historique des sorties',
                  Colors.orange,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HistoriqueSortiesPage(),
                    ),
                  ),
                ),
                _buildMenuItem(
                  context,
                  Icons.photo_library_rounded,
                  'Mes photos',
                  Colors.purple,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MesPhotosPage()),
                  ),
                ),
                _buildMenuItem(
                  context,
                  Icons.lock_reset_rounded,
                  'Changer le mot de passe',
                  Colors.teal,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ChangePasswordPage(),
                    ),
                  ),
                ),
                _buildMenuItem(
                  context,
                  Icons.settings_suggest_rounded,
                  'Paramètres',
                  Colors.blue,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ParametresPage()),
                  ),
                ),
                _buildMenuItem(
                  context,
                  Icons.shield_moon_outlined,
                  'Confidentialité',
                  Colors.green,
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ConfidentialitePage(),
                    ),
                  ),
                ),
              ]),

              const SizedBox(height: 20),

              // ── BOUTON DÉCONNEXION ────────────────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () => _showLogoutDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'Déconnexion',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Color.fromARGB(255, 255, 255, 255),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildMenuCard(BuildContext context, List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 16,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  ImageProvider _getProfileImage() {
    if (userPhotoUrl != null && userPhotoUrl!.isNotEmpty) {
      final url = userPhotoUrl!;
      if (url.startsWith('http')) {
        // If it's a localhost URL, replace with emulator IP
        if (url.contains('localhost') || url.contains('127.0.0.1')) {
           return NetworkImage(url.replaceAll('localhost', '10.0.2.2').replaceAll('127.0.0.1', '10.0.2.2'));
        }
        return NetworkImage(url);
      }
      if (url.startsWith('assets/')) return AssetImage(url);
      if (url.startsWith('frontend/assets/')) {
        return AssetImage(url.replaceAll('frontend/', ''));
      }
      // If relative, prepend media base URL
      return NetworkImage('${ApiConfig.baseUrl.replaceAll('/api', '')}/$url');
    }
    return const AssetImage('assets/images/profile_placeholder.png'); // Fallback if exists
  }

  // ── Camera button → change profile photo URL ───────────────────────────────
  void _showChangePhotoDialog() {
    final controller = TextEditingController(text: userPhotoUrl ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Changer la photo de profil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Collez l\'URL de votre nouvelle photo de profil :',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'https://...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.link),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[700],
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () async {
              final newUrl = controller.text.trim();
              Navigator.pop(ctx);
              if (newUrl.isEmpty) return;
              // Save the new photo URL to the backend
              try {
                final auth = context.read<AuthProvider>();
                final userId = auth.user?.id;
                if (userId != null) {
                  await ApiService.post('/photos', {
                    'user_id': userId,
                    'url': newUrl,
                    'caption': 'Photo de profil',
                  });
                }
              } catch (_) {}
              setState(() => userPhotoUrl = newUrl);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Photo de profil mise à jour !'),
                    backgroundColor: Colors.green,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Déconnexion'),
        content: const Text("Voulez-vous vraiment quitter l'application ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const Login()),
                  (route) => false,
                );
              }
            },
            child: const Text('Quitter', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

// ─── Change Password Page ─────────────────────────────────────────────────────
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final auth = context.read<AuthProvider>();
      final user = auth.user;
      if (user == null) return;

      final response = await ApiService.post('/auth/change-password', {
        'email': user.email,
        'currentPassword': _currentCtrl.text.trim(),
        'newPassword': _newCtrl.text.trim(),
      });
      setState(() => _isLoading = false);
      if (!mounted) return;
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mot de passe changé avec succès !'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      } else {
        final body = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(body['message'] ?? 'Erreur lors du changement'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur de connexion au serveur'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Changer le mot de passe'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              const Icon(Icons.lock_reset, size: 64, color: Colors.green),
              const SizedBox(height: 20),
              const Text(
                'Entrez votre mot de passe actuel puis choisissez un nouveau.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 30),
              // ── Mot de passe actuel ──────────────────────────────────────
              TextFormField(
                controller: _currentCtrl,
                obscureText: _hideCurrent,
                decoration: InputDecoration(
                  labelText: 'Mot de passe actuel',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _hideCurrent ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _hideCurrent = !_hideCurrent),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Champ requis' : null,
              ),
              const SizedBox(height: 16),
              // ── Nouveau mot de passe ─────────────────────────────────────
              TextFormField(
                controller: _newCtrl,
                obscureText: _hideNew,
                decoration: InputDecoration(
                  labelText: 'Nouveau mot de passe',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _hideNew ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () => setState(() => _hideNew = !_hideNew),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Champ requis';
                  if (v.length < 6) return 'Minimum 6 caractères';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // ── Confirmer nouveau ────────────────────────────────────────
              TextFormField(
                controller: _confirmCtrl,
                obscureText: _hideConfirm,
                decoration: InputDecoration(
                  labelText: 'Confirmer le nouveau mot de passe',
                  prefixIcon: const Icon(Icons.lock_clock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _hideConfirm ? Icons.visibility_off : Icons.visibility,
                    ),
                    onPressed: () =>
                        setState(() => _hideConfirm = !_hideConfirm),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Champ requis';
                  if (v != _newCtrl.text) {
                    return 'Les mots de passe ne correspondent pas';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Enregistrer',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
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

// ─── Historique des sorties ───────────────────────────────────────────────────
class HistoriqueSortiesPage extends StatefulWidget {
  const HistoriqueSortiesPage({super.key});

  @override
  State<HistoriqueSortiesPage> createState() => _HistoriqueSortiesPageState();
}

class _HistoriqueSortiesPageState extends State<HistoriqueSortiesPage> {
  List<dynamic> _sorties = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchHistorique();
  }

  Future<void> _fetchHistorique() async {
    try {
      final auth = context.read<AuthProvider>();
      final user = auth.user;
      if (user == null) {
        setState(() {
          _error = "Utilisateur non connecté";
          _isLoading = false;
        });
        return;
      }

      final response = await ApiService.get('/sorties');
      if (response.statusCode == 200) {
        final List<dynamic> allSorties = jsonDecode(response.body);
        final userSorties = allSorties
            .where(
              (s) => s['organisateur_id'].toString() == user.id.toString(),
            )
            .toList();
        setState(() {
          _sorties = userSorties;
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = "Erreur de chargement";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = "Erreur: ${e.toString()}";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des sorties'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : _sorties.isEmpty
          ? const Center(
              child: Text(
                "Aucun historique de sortie trouvé",
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView.builder(
              itemCount: _sorties.length,
              itemBuilder: (context, index) {
                final sortie = _sorties[index];
                String dateStr = '';
                try {
                  dateStr = sortie['date_depart']?.toString() ?? '';
                } catch (_) {}
                return _SortieCard(
                  title: sortie['titre'] ?? 'Sortie',
                  date: dateStr,
                  location: sortie['localisation'] ?? 'Lieu inconnu',
                  status: sortie['status'] ?? 'Terminée',
                );
              },
            ),
    );
  }
}

class _SortieCard extends StatelessWidget {
  final String title;
  final String date;
  final String location;
  final String status;

  const _SortieCard({
    required this.title,
    required this.date,
    required this.location,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green[100],
          child: Icon(Icons.terrain, color: Colors.green[700]),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('$location · $date'),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            status,
            style: TextStyle(color: Colors.green[700], fontSize: 12),
          ),
        ),
      ),
    );
  }
}

// ─── Mes Photos ───────────────────────────────────────────────────────────────
class MesPhotosPage extends StatefulWidget {
  const MesPhotosPage({super.key});

  @override
  State<MesPhotosPage> createState() => _MesPhotosPageState();
}

class _MesPhotosPageState extends State<MesPhotosPage> {
  List<dynamic> _photos = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchPhotos();
  }

  Widget _buildImage(String path) {
    if (path.isEmpty) {
      return const Icon(Icons.broken_image, color: Colors.grey);
    }
    
    String finalUrl = path;
    if (path.startsWith('http')) {
      if (path.contains('localhost') || path.contains('127.0.0.1')) {
        finalUrl = path.replaceAll('localhost', '10.0.2.2').replaceAll('127.0.0.1', '10.0.2.2');
      }
      return Image.network(
        finalUrl,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.broken_image, color: Colors.grey),
      );
    }
    
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.broken_image, color: Colors.grey),
      );
    }

    // Relative path
    final baseUrl = ApiConfig.baseUrl.replaceAll('/api', '');
    return Image.network(
      '$baseUrl/$path',
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) =>
          const Icon(Icons.broken_image, color: Colors.grey),
    );
  }

  Future<void> _fetchPhotos() async {
    try {
      final auth = context.read<AuthProvider>();
      final user = auth.user;
      if (user == null) {
        setState(() {
          _error = "Utilisateur non connecté";
          _isLoading = false;
        });
        return;
      }

      final response = await ApiService.get('/photos?user_id=${user.id}');
      if (response.statusCode == 200) {
        setState(() {
          _photos = jsonDecode(response.body);
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = "Erreur de chargement des photos";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = "Erreur: ${e.toString()}";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes photos'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : _photos.isEmpty
          ? const Center(
              child: Text(
                'Aucune photo trouvée',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _photos.length,
                itemBuilder: (context, index) {
                  final photo = _photos[index];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _buildImage(photo['url'] ?? ''),
                  );
                },
              ),
            ),
    );
  }
}

// ─── Paramètres ───────────────────────────────────────────────────────────────
class ParametresPage extends StatefulWidget {
  const ParametresPage({super.key});

  @override
  State<ParametresPage> createState() => _ParametresPageState();
}

class _ParametresPageState extends State<ParametresPage> {
  bool notificationsEnabled = true;
  bool emailUpdatesEnabled = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeModeNotifier,
        builder: (context, mode, _) {
          final isDark = mode == ThemeMode.dark;
          return ListView(
            children: [
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Notifications'),
                subtitle: const Text(
                  'Recevoir les notifications des nouvelles sorties',
                ),
                value: notificationsEnabled,
                activeColor: Colors.green[700],
                onChanged: (v) => setState(() => notificationsEnabled = v),
              ),
              const Divider(height: 1),
              // ── Dark mode ── connected to global notifier ──────────────
              SwitchListTile(
                title: const Text('Mode sombre'),
                subtitle: const Text(
                  "Utiliser un thème sombre dans l'application",
                ),
                value: isDark,
                activeColor: Colors.green[700],
                onChanged: (v) {
                  themeModeNotifier.value = v
                      ? ThemeMode.dark
                      : ThemeMode.light;
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                title: const Text('Mises à jour par e-mail'),
                subtitle: const Text('Recevoir des récapitulatifs par e-mail'),
                value: emailUpdatesEnabled,
                activeColor: Colors.green[700],
                onChanged: (v) => setState(() => emailUpdatesEnabled = v),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ─── Confidentialité ──────────────────────────────────────────────────────────
class ConfidentialitePage extends StatefulWidget {
  const ConfidentialitePage({super.key});

  @override
  State<ConfidentialitePage> createState() => _ConfidentialitePageState();
}

class _ConfidentialitePageState extends State<ConfidentialitePage> {
  bool profilePublic = true;
  bool shareLocation = false;
  bool messagesFromStrangers = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confidentialité'),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Gérez qui peut voir vos informations et comment vos données sont utilisées.',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(height: 16),
          SwitchListTile(
            title: const Text('Profil public'),
            subtitle: const Text(
              'Permettre aux autres utilisateurs de voir votre profil',
            ),
            value: profilePublic,
            activeColor: Colors.green[700],
            onChanged: (v) => setState(() => profilePublic = v),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Partage de localisation'),
            subtitle: const Text(
              'Autoriser le partage de votre position lors des sorties',
            ),
            value: shareLocation,
            activeColor: Colors.green[700],
            onChanged: (v) => setState(() => shareLocation = v),
          ),
          const Divider(height: 1),
          SwitchListTile(
            title: const Text('Messages des inconnus'),
            subtitle: const Text(
              'Autoriser les messages des utilisateurs que vous ne connaissez pas',
            ),
            value: messagesFromStrangers,
            activeColor: Colors.green[700],
            onChanged: (v) => setState(() => messagesFromStrangers = v),
          ),
        ],
      ),
    );
  }
}
