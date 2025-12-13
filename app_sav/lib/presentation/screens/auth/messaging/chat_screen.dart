// ==================== presentation/screens/messaging/chat_screen.dart ====================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:app_sav/core/widgets/loading_widget.dart';
import 'package:app_sav/config/theme/app_colors.dart';
import 'package:app_sav/presentation/providers/messaging_provider.dart';
import 'package:app_sav/presentation/providers/auth_provider.dart';
import 'widgets/message_bubble.dart';
import 'widgets/chat_input.dart'; 


class ChatScreen extends StatefulWidget {
  final int conversationId;
  final String technicienName;
  final String? technicienPhoto;
  
  const ChatScreen({
    Key? key,
    required this.conversationId,
    required this.technicienName,
    this.technicienPhoto,
  }) : super(key: key);
  
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  
  @override
  void initState() {
    super.initState();
    timeago.setLocaleMessages('fr', timeago.FrMessages());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final messagingProvider = Provider.of<MessagingProvider>(context, listen: false);
      messagingProvider.loadMessages(widget.conversationId);
    });
  }
  
  @override
  void dispose() {
    final messagingProvider = Provider.of<MessagingProvider>(context, listen: false);
    messagingProvider.leaveConversation();
    _scrollController.dispose();
    super.dispose();
  }
  
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: widget.technicienPhoto != null
                  ? ClipOval(
                      child: Image.network(
                        widget.technicienPhoto!,
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.person,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    )
                  : const Icon(
                      Icons.person,
                      size: 18,
                      color: Colors.white,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.technicienName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Text(
                    'Technicien',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // TODO: Options
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Consumer2<MessagingProvider, AuthProvider>(
              builder: (context, messagingProvider, authProvider, _) {
                if (messagingProvider.isLoadingMessages) {
                  return const LoadingWidget(message: 'Chargement des messages...');
                }
                
                if (messagingProvider.messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Aucun message',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Commencez la conversation',
                          style: TextStyle(
                            color: AppColors.textLight,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                
                final currentUserId = authProvider.currentUser?.id;
                
                // Scroll to bottom when new messages arrive
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _scrollToBottom();
                });
                
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                  ),
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 20,
                    ),
                    itemCount: messagingProvider.messages.length,
                    itemBuilder: (context, index) {
                      final message = messagingProvider.messages[index];
                      final isMe = message.senderId == currentUserId;
                      final showTime = index == 0 ||
                          messagingProvider.messages[index - 1].createdAt
                              .difference(message.createdAt)
                              .inMinutes
                              .abs() > 30;
                      
                      return Column(
                        children: [
                          if (showTime)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              child: Text(
                                timeago.format(
                                  message.createdAt,
                                  locale: 'fr',
                                ),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textLight,
                                ),
                              ),
                            ),
                          MessageBubble(
                            message: message.content,
                            isMe: isMe,
                            time: message.createdAt,
                            isRead: message.isRead,
                          ),
                        ],
                      );
                    },
                  ),
                );
              },
            ),
          ),
          ChatInput(
            conversationId: widget.conversationId,
            onMessageSent: _scrollToBottom,
          ),
        ],
      ),
    );
  }
}