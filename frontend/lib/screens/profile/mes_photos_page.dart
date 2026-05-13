import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:pfe_app/services/api_service.dart';
import 'package:pfe_app/config/api_config.dart';
import 'dart:convert';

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
