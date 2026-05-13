import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:pfe_app/services/api_service.dart';
import 'package:pfe_app/provider/auth_provider.dart';
import 'package:pfe_app/screens/userScreens/messages.dart';

import 'package:pfe_app/widgets/input/custom_input.dart';

class SelectUserPage extends StatefulWidget {
  const SelectUserPage({super.key});

  @override
  State<SelectUserPage> createState() => _SelectUserPageState();
}

class _SelectUserPageState extends State<SelectUserPage> {
  List<dynamic> _users = [];
  bool _isLoading = true;
  String? _currentUserId;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final auth = context.read<AuthProvider>();
    _currentUserId = auth.user?.id?.toString();

    try {
      final response = await ApiService.get('/users');
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (mounted) {
          setState(() {
            _users = data.where((u) => u['id'].toString() != _currentUserId).toList();
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      debugPrint("Error loading users: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<dynamic> get _filteredUsers => _users
      .where((u) => (u['nom'] ?? u['name'] ?? '').toLowerCase().contains(_search.toLowerCase()))
      .toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: Theme.of(context).brightness == Brightness.light
                ? [const Color(0xFFE8F5E9), Colors.white]
                : [const Color(0xFF1B5E20), const Color(0xFF121212)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Nouveau message',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: AppSearchField(
                  hintText: 'Rechercher un utilisateur...',
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),

              const SizedBox(height: 12),

              // User list
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _filteredUsers.isEmpty
                        ? const Center(
                            child: Text(
                              'Aucun utilisateur trouvé',
                              style: TextStyle(color: Colors.white70),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: _filteredUsers.length,
                            itemBuilder: (context, i) {
                              final user = _filteredUsers[i];
                              final name = user['nom'] ?? user['name'] ?? 'Utilisateur';
                              final initials = name.isNotEmpty
                                  ? (name.length > 1
                                      ? name.substring(0, 2).toUpperCase()
                                      : name.toUpperCase())
                                  : '??';

                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.blue.withOpacity(0.1),
                                    child: Text(
                                      initials,
                                      style: const TextStyle(
                                        color: Colors.blue,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    name,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text(user['role'] ?? 'user'),
                                  trailing: const Icon(Icons.chevron_right),
                                  onTap: () {
                                    final initials = name.isNotEmpty
                                        ? (name.length > 1
                                            ? name.substring(0, 2).toUpperCase()
                                            : name.toUpperCase())
                                        : '??';

                                    final convo = Conversation(
                                      id: user['id'].toString(),
                                      isGroup: false,
                                      name: name,
                                      lastMessage: '',
                                      time: '',
                                      unread: 0,
                                      initials: initials,
                                      avatarColor: Colors.blue,
                                      messages: [],
                                    );
                                    
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ChatPage(
                                          convo: convo,
                                          currentUserId: _currentUserId ?? '',
                                        ),
                                      ),
                                    ).then((_) {
                                      if (context.mounted) {
                                        Navigator.pop(context);
                                      }
                                    });
                                  },
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
