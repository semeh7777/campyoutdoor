import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:pfe_app/services/api_service.dart';
import 'dart:convert';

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
