import 'package:flutter/material.dart';
import 'package:myapp/models/comment_with_user.dart';

class CommentTile extends StatelessWidget {
  final CommentWithUser commentWithUser;

  const CommentTile({super.key, required this.commentWithUser});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(
        backgroundImage: commentWithUser.user.photoURL != null
            ? NetworkImage(commentWithUser.user.photoURL!)
            : null,
        child: commentWithUser.user.photoURL == null
            ? const Icon(Icons.person)
            : null,
      ),
      title: Text(commentWithUser.user.displayName ?? 'Anonymous'),
      subtitle: Text(commentWithUser.comment.text),
    );
  }
}
