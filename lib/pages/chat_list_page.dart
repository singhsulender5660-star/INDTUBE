import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/chat.dart';
import 'package:myapp/pages/chat_page.dart';
import 'package:myapp/providers.dart';
import 'package:timeago/timeago.dart' as timeago;

final chatListProvider = StreamProvider<List<Chat>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  final currentUserId = FirebaseAuth.instance.currentUser!.uid;
  return firestoreService.getChatList(currentUserId);
});

class ChatListPage extends ConsumerWidget {
  const ChatListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatList = ref.watch(chatListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chats'),
      ),
      body: chatList.when(
        data: (chats) {
          if (chats.isEmpty) {
            return const Center(child: Text('No chats yet.'));
          }
          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chat = chats[index];
              final user = chat.user;
              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: user.photoUrl != null
                      ? NetworkImage(user.photoUrl!)
                      : null,
                  child:
                      user.photoUrl == null ? const Icon(Icons.person) : null,
                ),
                title: Text(user.name ?? 'Unknown User'),
                subtitle: Text(chat.lastMessage),
                trailing: Text(timeago.format(chat.lastMessageTimestamp)),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ChatPage(
                        receiverId: user.uid,
                        receiverName: user.name ?? 'Unknown User',
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
