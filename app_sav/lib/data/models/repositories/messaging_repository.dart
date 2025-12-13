// ==================== data/repositories/messaging_repository.dart ====================
import '../services/api_service.dart';
import 'package:app_sav/data/models/message_model.dart';
import 'package:app_sav/core/constants/api_constants.dart';

class MessagingRepository {
  Future<List<ConversationModel>> getConversations() async {
    try {
      final response = await ApiService.get(ApiConstants.conversations);
      final List<dynamic> conversationsJson = response['conversations'];
      
      return conversationsJson
          .map((json) => ConversationModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des conversations: $e');
    }
  }
  
  Future<List<MessageModel>> getMessages(int conversationId) async {
    try {
      final response = await ApiService.get(
        '${ApiConstants.messages}/$conversationId',
      );
      final List<dynamic> messagesJson = response['messages'];
      
      return messagesJson
          .map((json) => MessageModel.fromJson(json))
          .toList();
    } catch (e) {
      throw Exception('Erreur lors de la récupération des messages: $e');
    }
  }
  
  Future<MessageModel> sendMessage(
    int conversationId,
    String content,
  ) async {
    try {
      final response = await ApiService.post(
        ApiConstants.sendMessage,
        {
          'conversation_id': conversationId,
          'content': content,
        },
      );
      
      return MessageModel.fromJson(response['message']);
    } catch (e) {
      throw Exception('Erreur lors de l\'envoi du message: $e');
    }
  }
  
  Future<void> markAsRead(int messageId) async {
    try {
      await ApiService.put(
        '${ApiConstants.messages}/$messageId/read',
        {},
      );
    } catch (e) {
      // Erreur silencieuse
    }
  }
}