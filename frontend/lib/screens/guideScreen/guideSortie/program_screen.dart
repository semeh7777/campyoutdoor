import 'package:flutter/material.dart';
import 'package:pfe_app/services/api_service.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'dart:convert';

class ProgramScreen extends StatefulWidget {
  const ProgramScreen({super.key});

  @override
  State<ProgramScreen> createState() => _ProgramScreenState();
}

class _ProgramScreenState extends State<ProgramScreen> {
  List<dynamic> _programItems = [];
  bool _isLoading = true;
  String? _assignedSortieId;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final auth = context.read<AuthProvider>();
      _assignedSortieId = auth.user?.sortieId?.toString();

      if (_assignedSortieId != null) {
        final response = await ApiService.get('/programme/$_assignedSortieId');
        if (response.statusCode == 200) {
          setState(() {
            _programItems = jsonDecode(response.body);
          });
        }
      }
    } catch (e) {
      debugPrint('Error loading program: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addProgramItem(String time, String activity, String description) async {
    if (_assignedSortieId == null) return;

    try {
      final response = await ApiService.post('/programme', {
        'sortie_id': _assignedSortieId,
        'heure': time,
        'activite': activity,
        'description': description,
      });

      if (response.statusCode == 201) {
        _loadData();
      }
    } catch (e) {
      debugPrint('Error adding program item: $e');
    }
  }

  void _showAddItemDialog() {
    final timeController = TextEditingController();
    final activityController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter une activité'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: timeController,
              decoration: const InputDecoration(hintText: 'Heure (ex: 08:00)'),
            ),
            TextField(
              controller: activityController,
              decoration: const InputDecoration(hintText: 'Activité'),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(hintText: 'Description'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              _addProgramItem(
                timeController.text,
                activityController.text,
                descController.text,
              );
              Navigator.pop(context);
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Programme de la Sortie'),
        backgroundColor: const Color(0xFF1B5E20),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _assignedSortieId == null
              ? const Center(child: Text('Aucune sortie assignée'))
              : _programItems.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.assignment_late_outlined, size: 60, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text('Aucun programme défini pour cette sortie'),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _showAddItemDialog,
                            child: const Text('Créer le programme'),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _programItems.length,
                      itemBuilder: (context, index) {
                        final item = _programItems[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 3,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green[100],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item['heure'].substring(0, 5),
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green[800],
                                ),
                              ),
                            ),
                            title: Text(
                              item['activite'],
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(item['description'] ?? ''),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline, color: Colors.red),
                              onPressed: () async {
                                final res = await ApiService.delete('/programme/${item['id']}');
                                if (res.statusCode == 200) _loadData();
                              },
                            ),
                          ),
                        );
                      },
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddItemDialog,
        backgroundColor: const Color(0xFF1B5E20),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
