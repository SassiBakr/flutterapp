import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class FileUploadPage extends StatefulWidget {
  const FileUploadPage({super.key});

  @override
  State<FileUploadPage> createState() => _FileUploadPageState();
}

class _FileUploadPageState extends State<FileUploadPage> {
  String? _fileName;
  String? _uploadedUrl;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Réquisitions / Upload')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              title: const Text('Fichier sélectionné'),
              subtitle: Text(_fileName ?? 'Aucun'),
            ),
            if (_uploadedUrl != null)
              ListTile(
                leading: const Icon(Icons.link),
                title: Text(_uploadedUrl!),
              ),
            const Spacer(),
            FilledButton.icon(
              icon: const Icon(Icons.upload_file),
              label: const Text('Choisir un fichier'),
              onPressed: _pick,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pick() async {
    final res = await FilePicker.platform.pickFiles();
    if (res != null && res.files.single.path != null) {
      setState(() {
        _fileName = res.files.single.name;
        _uploadedUrl = 'https://files.sav.local/${res.files.single.name}';
      });
    }
  }
}

