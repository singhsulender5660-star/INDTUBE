import 'package:myapp/models/user_profile.dart';

class Chat {
  final UserProfile user;
  final String lastMessage;
  final DateTime lastMessageTimestamp;

  Chat(
      {required this.user,
      required this.lastMessage,
      required this.lastMessageTimestamp});
}
