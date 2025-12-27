import 'package:flutter/material.dart';
import '../models/message_model.dart';
import 'avatar_widget.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final String userInitial;
  final Function(String)? onWordTap;

  const MessageBubble({
    Key? key,
    required this.message,
    required this.userInitial,
    this.onWordTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isSender = message.type == MessageType.sender;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: isSender
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isSender)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: AvatarWidget(initial: userInitial, size: 32),
            ),

          Expanded(
            child: Column(
              crossAxisAlignment: isSender
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onLongPress: () {
                    // Extract first word for meaning
                    final words = message.text.split(' ');
                    if (words.isNotEmpty && onWordTap != null) {
                      onWordTap!(words.first);
                    }
                  },
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.7,
                    ),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isSender ? Colors.blue[100] : Colors.grey[200],
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: isSender
                            ? const Radius.circular(16)
                            : const Radius.circular(4),
                        bottomRight: isSender
                            ? const Radius.circular(4)
                            : const Radius.circular(16),
                      ),
                    ),
                    child: SelectableText(
                      message.text,
                      style: TextStyle(
                        color: isSender ? Colors.black87 : Colors.black87,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message.timeFormatted,
                  style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                ),
              ],
            ),
          ),

          if (isSender)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: AvatarWidget(initial: 'Me', size: 32),
            ),
        ],
      ),
    );
  }
}
