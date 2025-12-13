// ==================== data/models/message_model.dart ====================
class MessageModel {
  final int? id;
  final int conversationId;
  final int senderId;
  final String content;
  final bool isRead;
  final DateTime createdAt;
  final String? senderName;
  final String? senderPhoto;
  
  MessageModel({
    this.id,
    required this.conversationId,
    required this.senderId,
    required this.content,
    this.isRead = false,
    required this.createdAt,
    this.senderName,
    this.senderPhoto,
  });
  
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'],
      conversationId: json['conversation_id'],
      senderId: json['sender_id'],
      content: json['content'] ?? '',
      isRead: json['is_read'] == 1 || json['is_read'] == true,
      createdAt: DateTime.parse(json['created_at']),
      senderName: json['sender_name'],
      senderPhoto: json['sender_photo'],
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'content': content,
      'is_read': isRead,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class ConversationModel {
  final int id;
  final int clientId;
  final int technicienId;
  final String technicienName;
  final String? technicienPhoto;
  final MessageModel? lastMessage;
  final int unreadCount;
  
  ConversationModel({
    required this.id,
    required this.clientId,
    required this.technicienId,
    required this.technicienName,
    this.technicienPhoto,
    this.lastMessage,
    this.unreadCount = 0,
  });
  
  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      id: json['id'],
      clientId: json['client_id'],
      technicienId: json['technicien_id'],
      technicienName: json['technicien_name'] ?? 'Technicien',
      technicienPhoto: json['technicien_photo'],
      lastMessage: json['last_message'] != null 
          ? MessageModel.fromJson(json['last_message']) 
          : null,
      unreadCount: json['unread_count'] ?? 0,
    );
  }
}