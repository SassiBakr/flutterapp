import 'package:flutter/material.dart';

class NotesPage extends StatelessWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final notes = [
      {'title': 'Note technicien', 'body': 'Remplacement connecteur OK', 'author': 'Tech 1'},
      {'title': 'Note client', 'body': 'Merci pour la rapidité', 'author': 'Client'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Notes techniques')),
      body: ListView.builder(
        itemCount: notes.length,
        itemBuilder: (context, index) {
          final n = notes[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.sticky_note_2_outlined),
              title: Text(n['title']!),
              subtitle: Text(n['body']!),
              trailing: Text(n['author']!),
            ),
          );
        },
      ),
    );
  }
}

