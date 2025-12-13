import 'package:flutter/material.dart';

import '../models/repair.dart';
import '../../chat/presentation/chat_page.dart';

class RepairDetailPage extends StatelessWidget {
  const RepairDetailPage({super.key, required this.repairId, required this.repair});

  final String repairId;
  final Repair repair;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(repair.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text('Statut'),
            subtitle: Text(repair.status),
          ),
          ListTile(
            title: const Text('Type'),
            subtitle: Text(repair.type ?? 'N/A'),
          ),
          ListTile(
            title: const Text('Technicien'),
            subtitle: Text(repair.technicianId ?? 'Assignation en attente'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.chat_outlined),
            title: const Text('Messagerie technicien'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ChatInjector(repairId: repairId)),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.rule_folder_outlined),
            title: const Text('Retour (RLV)'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.verified_user_outlined),
            title: const Text('Contrôle qualité'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.note_alt_outlined),
            title: const Text('Notes techniques'),
            onTap: () {},
          ),
        ],
      ),
    );
  }
}

