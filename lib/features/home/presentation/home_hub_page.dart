import 'package:flutter/material.dart';

import '../../auth/presentation/auth_page.dart';
import '../../chatbot/presentation/chatbot_page.dart';
import '../../files/presentation/file_upload_page.dart';
import '../../notes/presentation/notes_page.dart';
import '../../quality/presentation/quality_page.dart';
import '../../quiz/presentation/quiz_page.dart';
import '../../repairs/presentation/repairs_page.dart';
import '../../rlv/presentation/rlv_page.dart';

class HomeHubPage extends StatelessWidget {
  const HomeHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tiles = [
      _HubTile('Compte client', Icons.person, const AuthPage()),
      _HubTile('Réparations', Icons.build_circle_outlined, const RepairsPage()),
      _HubTile('Chatbot', Icons.smart_toy_outlined, const ChatbotPage()),
      _HubTile('RLV / Retours', Icons.assignment_return_outlined, const RlvPage()),
      _HubTile('Contrôle qualité', Icons.verified_outlined, const QualityPage()),
      _HubTile('Notes techniques', Icons.sticky_note_2_outlined, const NotesPage()),
      _HubTile('Quiz techniques', Icons.quiz_outlined, const QuizPage()),
      _HubTile('Réquisitions / Upload', Icons.upload_file, const FileUploadPage()),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Hub SAV')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: tiles.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemBuilder: (context, index) {
          final tile = tiles[index];
          return _HubCard(tile: tile);
        },
      ),
    );
  }
}

class _HubTile {
  _HubTile(this.title, this.icon, this.page);
  final String title;
  final IconData icon;
  final Widget page;
}

class _HubCard extends StatelessWidget {
  const _HubCard({required this.tile});
  final _HubTile tile;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => tile.page),
      ),
      child: Card(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(tile.icon, size: 32),
              const SizedBox(height: 8),
              Text(tile.title, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

