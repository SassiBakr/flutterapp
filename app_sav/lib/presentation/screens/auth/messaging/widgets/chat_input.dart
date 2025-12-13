// ==================== presentation/screens/messaging/widgets/chat_input.dart ====================
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_sav/config/theme/app_colors.dart';
import 'package:app_sav/presentation/providers/messaging_provider.dart';

class ChatInput extends StatefulWidget {
  final int conversationId;
  final VoidCallback? onMessageSent;
  
  const ChatInput({
    Key? key,
    required this.conversationId,
    this.onMessageSent,
  }) : super(key: key);
  
  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final TextEditingController _controller = TextEditingController();
  bool _hasText = false;
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    
    final messagingProvider = Provider.of<MessagingProvider>(
      context,
      listen: false,
    );
    
    _controller.clear();
    setState(() {
      _hasText = false;
    });
    
    await messagingProvider.sendMessage(widget.conversationId, text);
    
    widget.onMessageSent?.call();
  }
  
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Bouton pièce jointe
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.attach_file, color: AppColors.primary),
                onPressed: () {
                  // TODO: Pièce jointe
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Fonctionnalité à venir'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            
            // Champ de texte
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: TextField(
                  controller: _controller,
                  maxLines: null,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    hintText: 'Écrivez un message...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  onChanged: (text) {
                    setState(() {
                      _hasText = text.trim().isNotEmpty;
                    });
                  },
                  onSubmitted: (_) => _sendMessage(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            
            // Bouton d'envoi
            Consumer<MessagingProvider>(
              builder: (context, messagingProvider, _) {
                return Container(
                  decoration: BoxDecoration(
                    gradient: _hasText && !messagingProvider.isSending
                        ? AppColors.primaryGradient
                        : null,
                    color: !_hasText || messagingProvider.isSending
                        ? AppColors.background
                        : null,
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: messagingProvider.isSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.send,
                            color: _hasText ? Colors.white : AppColors.textLight,
                          ),
                    onPressed: _hasText && !messagingProvider.isSending
                        ? _sendMessage
                        : null,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}