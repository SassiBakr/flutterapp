// ==================== presentation/providers/messaging_provider.dart ====================
import 'package:flutter/material.dart';
import 'package:app_sav/data/models/repositories/messaging_repository.dart';
import 'package:app_sav/data/models/message_model.dart';
import 'package:app_sav/data/models/services/socket_service.dart';

class MessagingProvider with ChangeNotifier {
  final MessagingRepository _messagingRepository = MessagingRepository();
  
  List<ConversationModel> _conversations = [];
  List<MessageModel> _messages = [];
  bool _isLoadingConversations = false;
  bool _isLoadingMessages = false;
  bool _isSending = false;
  String? _errorMessage;
  int? _currentConversationId;
  
  List<ConversationModel> get conversations => _conversations;
  List<MessageModel> get messages => _messages;
  bool get isLoadingConversations => _isLoadingConversations;
  bool get isLoadingMessages => _isLoadingMessages;
  bool get isSending => _isSending;
  String? get errorMessage => _errorMessage;
  int? get currentConversationId => _currentConversationId;
  
  Future<void> loadConversations() async {
    _isLoadingConversations = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      _conversations = await _messagingRepository.getConversations();
      _isLoadingConversations = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoadingConversations = false;
      notifyListeners();
    }
  }
  
  Future<void> loadMessages(int conversationId) async {
    _isLoadingMessages = true;
    _errorMessage = null;
    _currentConversationId = conversationId;
    notifyListeners();
    
    try {
      _messages = await _messagingRepository.getMessages(conversationId);
      _isLoadingMessages = false;
      
      // Rejoindre la conversation via Socket.IO
      SocketService.joinConversation(conversationId);
      
      // Écouter les nouveaux messages
      _listenToNewMessages();
      
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoadingMessages = false;
      notifyListeners();
    }
  }
  
  Future<void> sendMessage(int conversationId, String content) async {
    if (content.trim().isEmpty) return;
    
    _isSending = true;
    notifyListeners();
    
    try {
      // Envoyer via API
      final message = await _messagingRepository.sendMessage(
        conversationId,
        content,
      );
      
      // Ajouter le message localement
      _messages.add(message);
      
      // Envoyer via Socket.IO pour le temps réel
      SocketService.sendMessage({
        'conversation_id': conversationId,
        'content': content,
        'created_at': message.createdAt.toIso8601String(),
      });
      
      _isSending = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isSending = false;
      notifyListeners();
    }
  }
  
  void _listenToNewMessages() {
    SocketService.onNewMessage((data) {
      final message = MessageModel.fromJson(data);
      
      // Ajouter le message si ce n'est pas un doublon
      if (!_messages.any((m) => m.id == message.id)) {
        _messages.add(message);
        notifyListeners();
      }
    });
  }
  
  void leaveConversation() {
    if (_currentConversationId != null) {
      SocketService.leaveConversation(_currentConversationId!);
      SocketService.offNewMessage();
      _currentConversationId = null;
    }
  }
  
  void clearMessages() {
    _messages.clear();
    leaveConversation();
    notifyListeners();
  }
  
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
  
  @override
  void dispose() {
    leaveConversation();
    super.dispose();
  }
}