import 'package:flutter/material.dart';
import 'package:pfe_app/screens/auth/login_screen.dart';
import 'package:pfe_app/services/api_service.dart';
import 'dart:convert';
import 'package:pfe_app/config/api_config.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:pfe_app/provider/sortie_provider.dart';

// Import sub-pages
import 'package:pfe_app/screens/profile/change_password_page.dart';
import 'package:pfe_app/screens/profile/historique_sorties_page.dart';
import 'package:pfe_app/screens/profile/mes_photos_page.dart';
import 'package:pfe_app/screens/profile/parametres_page.dart';
import 'package:pfe_app/screens/profile/confidentialite_page.dart';

// Import widgets
import 'package:pfe_app/screens/profile/profile_widgets.dart';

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
                  ProfileStatItem(label: 'Sorties', value: '$_sortiesCount'),
                  ProfileStatItem(label: 'Photos', value: '$_photosCount'),
                  ProfileStatItem(label: 'Amis', value: '0'),
                ],
              ),
              const SizedBox(height: 30),

              // ── MENU ─────────────────────────────────────────────────────
              ProfileMenuCard(children: [
                ProfileMenuItem(
                  icon: Icons.history_rounded,
                  title: 'Historique des sorties',
                  color: Colors.orange,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HistoriqueSortiesPage(),
                    ),
                  ),
                ),
                ProfileMenuItem(
                  icon: Icons.photo_library_rounded,
                  title: 'Mes photos',
                  color: Colors.purple,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MesPhotosPage()),
                  ),
                ),
                ProfileMenuItem(
                  icon: Icons.lock_reset_rounded,
                  title: 'Changer le mot de passe',
                  color: Colors.teal,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ChangePasswordPage(),
                    ),
                  ),
                ),
                ProfileMenuItem(
                  icon: Icons.settings_suggest_rounded,
                  title: 'Paramètres',
                  color: Colors.blue,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ParametresPage()),
                  ),
                ),
                ProfileMenuItem(
                  icon: Icons.shield_moon_outlined,
                  title: 'Confidentialité',
                  color: Colors.green,
                  onTap: () => Navigator.push(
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

  ImageProvider _getProfileImage() {
    if (userPhotoUrl != null && userPhotoUrl!.isNotEmpty) {
      final url = userPhotoUrl!;
      if (url.startsWith('http')) {
        if (url.contains('localhost') || url.contains('127.0.0.1')) {
           return NetworkImage(url.replaceAll('localhost', '10.0.2.2').replaceAll('127.0.0.1', '10.0.2.2'));
        }
        return NetworkImage(url);
      }
      if (url.startsWith('assets/')) return AssetImage(url);
      if (url.startsWith('frontend/assets/')) {
        return AssetImage(url.replaceAll('frontend/', ''));
      }
      return NetworkImage('${ApiConfig.baseUrl.replaceAll('/api', '')}/$url');
    }
    return const AssetImage('assets/images/profile_placeholder.png');
  }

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
