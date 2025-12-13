import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/chat_message.dart';

class ChatWsService {
  ChatWsService(String repairId)
      : _channel = WebSocketChannel.connect(
          Uri.parse('ws://localhost:3000/socket.io/?repairId=$repairId'),
        );

  final WebSocketChannel _channel;

  Stream<ChatMessage> messages() => _channel.stream.map((data) {
        final json = data is String ? data : utf8.decode(data as List<int>);
        final map = jsonDecode(json) as Map<String, dynamic>;
        return ChatMessage.fromJson(map);
      });

  void send(Map<String, dynamic> payload) {
    _channel.sink.add(jsonEncode(payload));
  }

  void dispose() => _channel.sink.close();
}

