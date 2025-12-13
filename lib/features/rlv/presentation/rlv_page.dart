import 'package:flutter/material.dart';

class RlvPage extends StatelessWidget {
  const RlvPage({super.key});

  @override
  Widget build(BuildContext context) {
    final rlvs = [
      {'id': 'rlv1', 'repair': 'Batterie iPhone', 'status': 'En attente validation'},
      {'id': 'rlv2', 'repair': 'Écran', 'status': 'Validé par client'},
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Retours (RLV)')),
      body: ListView.builder(
        itemCount: rlvs.length,
        itemBuilder: (context, index) {
          final r = rlvs[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.assignment_return_outlined),
              title: Text(r['repair']!),
              subtitle: Text(r['status']!),
              trailing: FilledButton(
                onPressed: () {},
                child: const Text('Valider'),
              ),
            ),
          );
        },
      ),
    );
  }
}

