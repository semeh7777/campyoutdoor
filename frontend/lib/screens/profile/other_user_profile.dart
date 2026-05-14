import 'package:flutter/material.dart';
import 'package:pfe_app/services/api_service.dart';
import 'dart:convert';
import 'package:pfe_app/config/api_config.dart';
import 'package:pfe_app/screens/profile/profile_widgets.dart';

class OtherUserProfile extends StatefulWidget {
  final int userId;
  const OtherUserProfile({super.key, required this.userId});

  @override
  State<OtherUserProfile> createState() => _OtherUserProfileState();
}

class _OtherUserProfileState extends State<OtherUserProfile> {
  bool _isLoading = true;
  String userName = '';
  String userEmail = '';
  String userRole = '';
  String? userPhotoUrl;
  int _sortiesCount = 0;
  int _photosCount = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      // 1. Load basic user info
      final response = await ApiService.get('/users/${widget.userId}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            userName = data['nom'] ?? 'Utilisateur';
            userEmail = data['email'] ?? '';
            userRole = data['role'] ?? 'user';
          });
        }
      }

      // 2. Load photos count & profile pic
      final responsePhotos = await ApiService.get('/photos?user_id=${widget.userId}');
      if (responsePhotos.statusCode == 200) {
        final List<dynamic> photosData = jsonDecode(responsePhotos.body);
        if (mounted) {
          setState(() {
            _photosCount = photosData.length;
            if (photosData.isNotEmpty) {
              userPhotoUrl = photosData[0]['url'];
            }
          });
        }
      }

      // 3. Load sorties count (mock or actual if possible)
      // For now, let's just use a placeholder or check sorties if SortieProvider was available
      // but since this is a separate page, we'll keep it simple or fetch from API if exists.

      if (mounted) setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(userName),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: isDark ? Colors.white : Colors.black,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [const Color(0xFF1B5E20), const Color(0xFF121212)]
                : [const Color.fromARGB(255, 168, 215, 172), Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.green))
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 100),
                    // ── AVATAR ──────────────────────────────────────────────────
                    Center(
                      child: Container(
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
                    ),
                    const SizedBox(height: 15),
                    Text(
                      userName,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        userRole.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    // ── STATS ────────────────────────────────────────────────────
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ProfileStatItem(label: 'Sorties', value: '$_sortiesCount'),
                        ProfileStatItem(label: 'Photos', value: '$_photosCount'),
                        ProfileStatItem(label: 'Expériences', value: '0'), // Can be fetched later
                      ],
                    ),
                    const SizedBox(height: 40),

                    // ── ACTION BUTTONS ──────────────────────────────────────────
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {}, // Future: Send message
                            icon: const Icon(Icons.message_rounded),
                            label: const Text('Message'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green[700],
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {}, // Future: Add friend
                            icon: const Icon(Icons.person_add_rounded),
                            label: const Text('Suivre'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.green[700],
                              side: BorderSide(color: Colors.green[700]!),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    
                    // ── RECENT ACTIVITY ─────────────────────────────────────────
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Activité récente',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        children: [
                          Icon(Icons.history_rounded, size: 40, color: Colors.grey[400]),
                          const SizedBox(height: 10),
                          const Text(
                            'Bientôt disponible : Fil d\'activités de l\'utilisateur',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
      ),
    );
  }

  ImageProvider _getProfileImage() {
    if (userPhotoUrl != null && userPhotoUrl!.isNotEmpty) {
      return NetworkImage(ApiConfig.normalizeUrl(userPhotoUrl!));
    }
    return const AssetImage('assets/images/profile_placeholder.png');
  }
}
