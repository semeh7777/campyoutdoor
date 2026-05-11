import 'package:flutter/material.dart';
import 'package:pfe_app/models/materiel_model.dart';
import 'package:pfe_app/services/api_service.dart';
import 'package:pfe_app/services/auth_service.dart';
import 'package:pfe_app/config/api_config.dart';
import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';

class MaterielsGuideScreen extends StatefulWidget {
  const MaterielsGuideScreen({super.key});

  @override
  State<MaterielsGuideScreen> createState() => _MaterielsGuideScreenState();
}

class _MaterielsGuideScreenState extends State<MaterielsGuideScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Materiel> _myMateriels = [];
  List<LocationMateriel> _receivedReservations = [];
  bool _isLoading = true;
  String? _guideId;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final user = await AuthService.getCurrentUser();
    _guideId = user['id'].toString();

    await Future.wait([
      _fetchMyMateriels(),
      _fetchReceivedReservations(),
    ]);

    if (mounted) setState(() => _isLoading = false);
  }

  String normalizeUrl(String url) {
    if (url.isEmpty) return '';
    if (url.startsWith('http')) return url;
    
    // Convert /api to /
    final base = ApiConfig.baseUrl.replaceAll('/api', '');
    return '$base$url';
  }

  Future<void> _fetchMyMateriels() async {
    try {
      final res = await ApiService.get('/materiels/guide/$_guideId');
      if (res.statusCode == 200) {
        final List<dynamic> data = jsonDecode(res.body);
        _myMateriels = data.map((m) => Materiel.fromJson(m)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching materiels: $e');
    }
  }

  Future<void> _fetchReceivedReservations() async {
    try {
      final res = await ApiService.get('/materiels/reservations/guide/$_guideId');
      if (res.statusCode == 200) {
        final List<dynamic> data = jsonDecode(res.body);
        _receivedReservations = data.map((r) => LocationMateriel.fromJson(r)).toList();
      }
    } catch (e) {
      debugPrint('Error fetching reservations: $e');
    }
  }

  Future<void> _deleteMateriel(int id) async {
    try {
      final res = await ApiService.delete('/materiels/$id');
      if (res.statusCode == 200) {
        _loadData();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Matériel supprimé')));
      }
    } catch (e) {
      debugPrint('Error deleting: $e');
    }
  }

  Future<void> _updateReservationStatus(int id, String status) async {
    try {
      final res = await ApiService.put('/materiels/reservations/$id/status', {'status': status});
      if (res.statusCode == 200) {
        _loadData();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Statut mis à jour : $status')));
      }
    } catch (e) {
      debugPrint('Error updating status: $e');
  }}

  void _showAddEditDialog([Materiel? materiel]) {
    final nomController = TextEditingController(text: materiel?.nom ?? '');
    final descController = TextEditingController(text: materiel?.description ?? '');
    final prixController = TextEditingController(text: materiel?.prixLocation.toString() ?? '');
    final dispoController = TextEditingController(text: materiel?.disponibilite.toString() ?? '1');
    
    List<XFile> pickedFiles = [];
    List<String> currentImages = materiel?.images ?? [];
    bool isUploading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(materiel == null ? 'Ajouter un matériel' : 'Modifier le matériel'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Multi-Image Picker / Preview
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Photos du matériel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 100,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      // Button to add more images
                      GestureDetector(
                        onTap: () async {
                          final List<XFile> images = await _picker.pickMultiImage();
                          if (images.isNotEmpty) {
                            setDialogState(() {
                              pickedFiles.addAll(images);
                            });
                          }
                        },
                        child: Container(
                          width: 80,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[300]!),
                          ),
                          child: const Icon(Icons.add_a_photo, color: Colors.grey),
                        ),
                      ),
                      // Current images (from server)
                      ...currentImages.map((url) => Stack(
                        children: [
                          Container(
                            width: 80,
                            margin: const EdgeInsets.only(right: 8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.network(normalizeUrl(url), fit: BoxFit.cover),
                            ),
                          ),
                          Positioned(
                            top: 0, right: 8,
                            child: GestureDetector(
                              onTap: () => setDialogState(() => currentImages.remove(url)),
                              child: const CircleAvatar(radius: 10, backgroundColor: Colors.red, child: Icon(Icons.close, size: 12, color: Colors.white)),
                            ),
                          ),
                        ],
                      )),
                      // Newly picked images
                      ...pickedFiles.map((file) => Stack(
                        children: [
                          Container(
                            width: 80,
                            margin: const EdgeInsets.only(right: 8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: kIsWeb 
                                  ? Image.network(file.path, fit: BoxFit.cover)
                                  : Image.file(File(file.path), fit: BoxFit.cover),
                            ),
                          ),
                          Positioned(
                            top: 0, right: 8,
                            child: GestureDetector(
                              onTap: () => setDialogState(() => pickedFiles.remove(file)),
                              child: const CircleAvatar(radius: 10, backgroundColor: Colors.red, child: Icon(Icons.close, size: 12, color: Colors.white)),
                            ),
                          ),
                        ],
                      )),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextField(controller: nomController, decoration: const InputDecoration(labelText: 'Nom', border: OutlineInputBorder())),
                const SizedBox(height: 12),
                TextField(controller: descController, decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()), maxLines: 2),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: TextField(controller: prixController, decoration: const InputDecoration(labelText: 'Prix / Jour', border: OutlineInputBorder()), keyboardType: TextInputType.number)),
                    const SizedBox(width: 12),
                    Expanded(child: TextField(controller: dispoController, decoration: const InputDecoration(labelText: 'Quantité', border: OutlineInputBorder()), keyboardType: TextInputType.number)),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: isUploading ? null : () async {
                if (nomController.text.isEmpty || prixController.text.isEmpty) {
                  return;
                }

                setDialogState(() => isUploading = true);

                try {
                  List<String> finalImages = List.from(currentImages);

                  // Upload new images
                  for (var file in pickedFiles) {
                    final uploadRes = await ApiService.uploadFile('/upload', file.path);
                    if (uploadRes.statusCode == 200) {
                      final uploadData = jsonDecode(uploadRes.body);
                      finalImages.add(uploadData['url']);
                    }
                  }

                  final data = {
                    'nom': nomController.text,
                    'description': descController.text,
                    'prix_location': double.parse(prixController.text),
                    'disponibilite': int.parse(dispoController.text),
                    'images': finalImages, // Send as list, backend handles JSON stringify
                    'guide_id': int.parse(_guideId!),
                  };

                  if (materiel == null) {
                    await ApiService.post('/materiels', data);
                  } else {
                    await ApiService.put('/materiels/${materiel.id}', data);
                  }
                  
                  if (context.mounted) {
                    Navigator.pop(context);
                    _loadData();
                  }
                } catch (e) {
                  debugPrint('Error saving materiel: $e');
                } finally {
                  setDialogState(() => isUploading = false);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20), foregroundColor: Colors.white),
              child: isUploading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion Matériels'),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.amber,
          tabs: const [
            Tab(text: 'Mes Matériels', icon: Icon(Icons.inventory)),
            Tab(text: 'Réservations', icon: Icon(Icons.list_alt)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildMaterielsTab(),
                _buildReservationsTab(),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEditDialog(),
        backgroundColor: const Color(0xFF1B5E20),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildMaterielsTab() {
    if (_myMateriels.isEmpty) {
      return const Center(child: Text('Aucun matériel ajouté.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _myMateriels.length,
      itemBuilder: (context, index) {
        final mat = _myMateriels[index];
        return Card(
          elevation: 4,
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: mat.firstImage.isNotEmpty
                  ? Image.network(normalizeUrl(mat.firstImage), width: 60, height: 60, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.image))
                  : const Icon(Icons.image, size: 60),
            ),
            title: Text(mat.nom, style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(mat.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text('${mat.prixLocation} DT / jour', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                Text('Dispo: ${mat.disponibilite}'),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () => _showAddEditDialog(mat)),
                IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => _deleteMateriel(mat.id)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildReservationsTab() {
    if (_receivedReservations.isEmpty) {
      return const Center(child: Text('Aucune réservation reçue.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _receivedReservations.length,
      itemBuilder: (context, index) {
        final res = _receivedReservations[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(res.materielNom ?? 'Matériel inconnu', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    _buildStatusChip(res.status),
                  ],
                ),
                const Divider(),
                Text('Client: ${res.clientNom}'),
                Text('Tél: ${res.clientTel}'),
                Text('Période: ${res.dateDebut.day}/${res.dateDebut.month} au ${res.dateFin.day}/${res.dateFin.month}'),
                Text('Quantité: ${res.quantite}'),
                Text('Total: ${res.prixTotal} DT', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                if (res.status == 'en attente')
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => _updateReservationStatus(res.id, 'annulé'),
                        child: const Text('Refuser', style: TextStyle(color: Colors.red)),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () => _updateReservationStatus(res.id, 'confirmé'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                        child: const Text('Confirmer'),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusChip(String status) {
    Color color = Colors.grey;
    if (status == 'confirmé') color = Colors.green;
    if (status == 'annulé') color = Colors.red;
    if (status == 'en attente') color = Colors.orange;

    return Chip(
      label: Text(status, style: const TextStyle(color: Colors.white, fontSize: 12)),
      backgroundColor: color,
      padding: EdgeInsets.zero,
    );
  }
}
