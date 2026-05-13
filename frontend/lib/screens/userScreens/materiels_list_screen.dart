import 'package:flutter/material.dart';
import 'package:pfe_app/models/materiel_model.dart';
import 'package:pfe_app/services/api_service.dart';
import 'package:pfe_app/services/auth_service.dart';
import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:pfe_app/config/api_config.dart';

class MaterielsListScreen extends StatefulWidget {
  const MaterielsListScreen({super.key});

  @override
  State<MaterielsListScreen> createState() => _MaterielsListScreenState();
}

class _MaterielsListScreenState extends State<MaterielsListScreen> {
  List<Materiel> _materiels = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchMateriels();
  }

  Future<void> _fetchMateriels() async {
    setState(() => _isLoading = true);
    try {
      final res = await ApiService.get('/materiels');
      if (res.statusCode == 200) {
        final List<dynamic> data = jsonDecode(res.body);
        _materiels = data.map((m) => Materiel.fromJson(m)).toList();
      }
    } catch (e) {
      debugPrint('Error: $e');
    }
    if (mounted) setState(() => _isLoading = false);
  }

  void _showBookingDialog(Materiel mat) {
    DateTime? startDate;
    DateTime? endDate;
    final qtyController = TextEditingController(text: '1');

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text('Louer ${mat.nom}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Prix: ${mat.prixLocation} DT / jour'),
              const SizedBox(height: 10),
              ListTile(
                title: Text(startDate == null ? 'Date début' : DateFormat('dd/MM/yyyy').format(startDate!)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => startDate = picked);
                },
              ),
              ListTile(
                title: Text(endDate == null ? 'Date fin' : DateFormat('dd/MM/yyyy').format(endDate!)),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: startDate ?? DateTime.now(),
                    firstDate: startDate ?? DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => endDate = picked);
                },
              ),
              TextField(
                controller: qtyController,
                decoration: const InputDecoration(labelText: 'Quantité'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: (startDate == null || endDate == null) ? null : () async {
                final qty = int.tryParse(qtyController.text) ?? 1;
                final user = await AuthService.getCurrentUser();
                final days = endDate!.difference(startDate!).inDays + 1;
                final totalPrice = mat.prixLocation * days * qty;

                final data = {
                  'user_id': user['id'],
                  'materiel_id': mat.id,
                  'date_debut': DateFormat('yyyy-MM-dd').format(startDate!),
                  'date_fin': DateFormat('yyyy-MM-dd').format(endDate!),
                  'quantite': qty,
                  'prix_total': totalPrice,
                };

                final res = await ApiService.post('/materiels/rent', data);
                if (res.statusCode == 201) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Demande de location envoyée !')));
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B5E20), foregroundColor: Colors.white),
              child: const Text('Confirmer'),
            ),
          ],
        ),
      ),
    );
  }

  String normalizeUrl(String url) {
    if (url.isEmpty) return '';

    String cleanUrl = url.trim().replaceAll('"', '').replaceAll("'", "");

    if (cleanUrl.startsWith('http')) {
      if (cleanUrl.contains('localhost') || cleanUrl.contains('127.0.0.1')) {
        return cleanUrl.replaceAll('localhost', '10.0.2.2').replaceAll('127.0.0.1', '10.0.2.2');
      }
      return cleanUrl;
    }

    // Prepend media base URL for relative paths
    final baseUrl = ApiConfig.mediaBaseUrl;
    if (cleanUrl.startsWith('/')) {
      return '$baseUrl$cleanUrl';
    }
    return '$baseUrl/$cleanUrl';
  }

  void _showMaterielDetails(Materiel mat) {
    int currentImageIndex = 0;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Gallery
                Stack(
                  children: [
                    Container(
                      height: 250,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                        child: mat.images.isNotEmpty
                            ? PageView.builder(
                                itemCount: mat.images.length,
                                onPageChanged: (index) => setDialogState(() => currentImageIndex = index),
                                itemBuilder: (context, index) => Image.network(
                                  normalizeUrl(mat.images[index]),
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image, size: 80)),
                                ),
                              )
                            : const Center(child: Icon(Icons.image, size: 80)),
                      ),
                    ),
                    if (mat.images.length > 1)
                      Positioned(
                        bottom: 12, right: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
                          child: Text('${currentImageIndex + 1}/${mat.images.length}', style: const TextStyle(color: Colors.white, fontSize: 12)),
                        ),
                      ),
                    Positioned(
                      top: 10, right: 10,
                      child: CircleAvatar(
                        backgroundColor: Colors.white,
                        child: IconButton(icon: const Icon(Icons.close, color: Colors.black), onPressed: () => Navigator.pop(context)),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(mat.nom, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('${mat.prixLocation} DT / jour', style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      const Text('Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(mat.description.isNotEmpty ? mat.description : 'Aucune description disponible.'),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Icon(Icons.person, size: 18, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text('Guide: ${mat.guideNom ?? "Inconnu"}', style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: mat.disponibilite > 0 
                            ? () {
                                Navigator.pop(context);
                                _showBookingDialog(mat);
                              } 
                            : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1B5E20),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: Text(mat.disponibilite > 0 ? 'Louer maintenant' : 'Indisponible'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Location de Matériels'),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.75,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _materiels.length,
              itemBuilder: (context, index) {
                final mat = _materiels[index];
                return GestureDetector(
                  onTap: () => _showMaterielDetails(mat),
                  child: Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    clipBehavior: Clip.antiAlias,
                    elevation: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: mat.firstImage.isNotEmpty
                              ? Image.network(normalizeUrl(mat.firstImage), width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Center(child: Icon(Icons.image, size: 50)))
                              : const Center(child: Icon(Icons.image, size: 50)),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(mat.nom, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                              Text('${mat.prixLocation} DT / jour', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
                              Text('Dispo: ${mat.disponibilite}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                              const SizedBox(height: 5),
                              SizedBox(
                                width: double.infinity,
                                height: 30,
                                child: ElevatedButton(
                                  onPressed: mat.disponibilite > 0 ? () => _showBookingDialog(mat) : null,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF1B5E20),
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.zero,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: Text(mat.disponibilite > 0 ? 'Réserver' : 'Indisponible', style: const TextStyle(fontSize: 12)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
