import 'dart:convert';

import '../../../core/network/api_client.dart';
import '../models/chat_message.dart';

class ChatService {
  ChatService(this._api);
  final ApiClient _api;

  Future<List<ChatMessage>> list(String repairId) async {
    final res = await _api.get('/repairs/$repairId/messages');
    final list = jsonDecode(res.body) as List<dynamic>;
    return list.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ChatMessage> send(String repairId, String body) async {
    final res = await _api.post('/repairs/$repairId/messages', body: {'body': body});
    return ChatMessage.fromJson(jsonDecode(res.body) as Map<String, dynamic>);
  }
}

