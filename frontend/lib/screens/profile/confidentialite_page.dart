import 'package:flutter/material.dart';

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
