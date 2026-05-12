import 'package:flutter/material.dart';

class AppListItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget? leading;
  final List<Widget>? actions;
  final VoidCallback? onTap;

  const AppListItem({
    super.key,
    required this.title,
    required this.subtitle,
    this.leading,
    this.actions,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: leading ??
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF27BA65).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.location_on, color: Color(0xFF27BA65)),
            ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
        ),
        trailing: actions != null ? Row(mainAxisSize: MainAxisSize.min, children: actions!) : null,
      ),
    );
  }
}

class AppEmptyState extends StatelessWidget {
  final String message;
  final IconData icon;

  const AppEmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: const Color(0xFF94A3B8)),
          const SizedBox(height: 16),
          Text(
            message,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 16),
          ),
        ],
      ),
    );
  }
}




// hedhi fiha les widgets personnalisés mta3 les listes, ken 7ab tbadl chi haja mta3 les listes, badlha houni w bech ykoun effect 3la kol les fichiers li yesta3mlouha. Fiha zeda AppEmptyState li hiya widget khusus lil empty states, fiha styling mta3ha w icon par défaut ta3 inbox_outlined, ken 7ab tbadlha badlha b chi icon akhor.