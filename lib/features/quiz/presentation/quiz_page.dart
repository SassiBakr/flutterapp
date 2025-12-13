import 'package:flutter/material.dart';

class QuizPage extends StatelessWidget {
  const QuizPage({super.key});

  @override
  Widget build(BuildContext context) {
    final quizzes = [
      {'title': 'Quiz sécurité électrique', 'date': '2025-01-15', 'result': '86%'},
      {'title': 'Quiz micro-soudure', 'date': '2025-02-05', 'result': 'À faire'},
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Quiz techniques')),
      body: ListView.builder(
        itemCount: quizzes.length,
        itemBuilder: (context, index) {
          final q = quizzes[index];
          return Card(
            child: ListTile(
              leading: const Icon(Icons.quiz_outlined),
              title: Text(q['title']!),
              subtitle: Text('Date: ${q['date']}'),
              trailing: Text(q['result']!),
            ),
          );
        },
      ),
    );
  }
}

