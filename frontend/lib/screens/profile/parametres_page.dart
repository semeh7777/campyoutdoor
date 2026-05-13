import 'package:flutter/material.dart';
import 'package:pfe_app/theme/theme_notifier.dart';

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
