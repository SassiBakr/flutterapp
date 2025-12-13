import 'package:flutter/material.dart';

class QualityPage extends StatelessWidget {
  const QualityPage({super.key});

  @override
  Widget build(BuildContext context) {
    final checks = [
      {'repair': 'Changement écran', 'status': 'Validé', 'comment': 'OK'},
      {'repair': 'Batterie', 'status': 'Rejeté', 'comment': 'Autonomie faible'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Contrôle qualité')),
      body: ListView.builder(
        itemCount: checks.length,
        itemBuilder: (context, index) {
          final c = checks[index];
          return Card(
            child: ListTile(
              title: Text(c['repair']!),
              subtitle: Text('Commentaire: ${c['comment']}'),
              trailing: Chip(
                label: Text(c['status']!),
                backgroundColor: c['status'] == 'Validé' ? Colors.green.shade100 : Colors.red.shade100,
              ),
            ),
          );
        },
      ),
    );
  }
}

