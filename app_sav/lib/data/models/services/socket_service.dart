// ==================== data/services/socket_service.dart ====================
import 'package:socket_io_client/socket_io_client.dart' as IO;
import 'package:app_sav/core/utils/shared_prefs.dart'; 
import 'package:app_sav/core/constants/api_constants.dart';

class SocketService {
  static IO.Socket? _socket;
  static bool _isConnected = false;
  
  static Future<void> connect() async {
    if (_isConnected) return;
    
    final token = await SharedPrefs.getToken();
    
    _socket = IO.io(
      ApiConstants.socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .setExtraHeaders({'Authorization': 'Bearer $token'})
          .build(),
    );
    
    _socket!.connect();
    
    _socket!.onConnect((_) {
      print('Socket connecté');
      _isConnected = true;
    });
    
    _socket!.onDisconnect((_) {
      print('Socket déconnecté');
      _isConnected = false;
    });
    
    _socket!.onError((error) {
      print('Erreur Socket: $error');
    });
  }
  
  static void disconnect() {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    _isConnected = false;
  }
  
  static void joinConversation(int conversationId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('join_conversation', conversationId);
    }
  }
  
  static void leaveConversation(int conversationId) {
    if (_socket != null && _isConnected) {
      _socket!.emit('leave_conversation', conversationId);
    }
  }
  
  static void sendMessage(Map<String, dynamic> messageData) {
    if (_socket != null && _isConnected) {
      _socket!.emit('send_message', messageData);
    }
  }
  
  static void onNewMessage(Function(dynamic) callback) {
    _socket?.on('new_message', callback);
  }
  
  static void onMessageRead(Function(dynamic) callback) {
    _socket?.on('message_read', callback);
  }
  
  static void offNewMessage() {
    _socket?.off('new_message');
  }
  
  static void offMessageRead() {
    _socket?.off('message_read');
  }
  
  static bool get isConnected => _isConnected;
}