import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/chat_message.dart';
import 'package:myapp/providers.dart';

class ConversationPage extends ConsumerStatefulWidget {
  final String receiverId;
  final String receiverName;

  const ConversationPage({
    super.key,
    required this.receiverId,
    required this.receiverName,
  });

  @override
  ConsumerState<ConversationPage> createState() => _ConversationPageState();
}

class _ConversationPageState extends ConsumerState<ConversationPage> {
  final _messageController = TextEditingController();

  void _sendMessage() {
    final user = ref.read(firebaseAuthProvider).currentUser;
    if (user == null || _messageController.text.isEmpty) return;

    final message = ChatMessage(
      senderId: user.uid,
      receiverId: widget.receiverId,
      message: _messageController.text,
      timestamp: DateTime.now(),
    );

    ref.read(firestoreServiceProvider).sendMessage(message);
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(firebaseAuthProvider).currentUser;
    final messagesStream = ref.watch(
      conversationProvider((user?.uid ?? '', widget.receiverId)),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.receiverName),
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesStream.when(
              data: (messages) {
                return ListView.builder(
                  reverse: true,
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMe = message.senderId == user?.uid;
                    return Align(
                      alignment:
                          isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                            vertical: 5, horizontal: 10),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isMe ? Colors.blue : Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          message.message,
                          style: TextStyle(
                            color: isMe ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Type a message...',
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final conversationProvider = StreamProvider.autoDispose
    .family<List<ChatMessage>, (String, String)>((ref, userIds) {
  return ref
      .watch(firestoreServiceProvider)
      .getConversation(userIds.$1, userIds.$2);
});
