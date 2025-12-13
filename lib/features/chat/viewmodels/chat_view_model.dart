import 'package:flutter/material.dart';

import '../models/chat_message.dart';
import '../services/chat_service.dart';

class ChatViewModel extends ChangeNotifier {
  ChatViewModel(this._service, this.repairId);
  final ChatService _service;
  final String repairId;

  List<ChatMessage> messages = [];
  bool loading = false;

  Future<void> load() async {
    loading = true;
    notifyListeners();
    messages = await _service.list(repairId);
    loading = false;
    notifyListeners();
  }

  Future<void> send(String body) async {
    final msg = await _service.send(repairId, body);
    messages = [...messages, msg];
    notifyListeners();
  }
}

