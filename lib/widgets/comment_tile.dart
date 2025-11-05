import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/comment_with_user.dart';
import 'package:myapp/providers.dart';
import 'package:myapp/services/comments_service.dart';
import 'package:timeago/timeago.dart' as timeago;

class CommentTile extends HookConsumerWidget {
  final CommentWithUser comment;
  final String videoId;

  const CommentTile({super.key, required this.comment, required this.videoId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TextEditingController _replyController = TextEditingController();
    final currentUser = ref.watch(authStateChangesProvider).asData?.value;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundImage: NetworkImage(comment.user.profileImageUrl),
                radius: 20,
              ),
              const SizedBox(width: 12.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          comment.user.displayName,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          timeago.format(comment.comment.timestamp.toDate()),
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12.0),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4.0),
                    Text(comment.comment.text),
                    if (currentUser != null)
                      TextButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Reply to comment'),
                              content: TextField(
                                controller: _replyController,
                                decoration: const InputDecoration(
                                  hintText: 'Add a reply...',
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    if (_replyController.text.isNotEmpty) {
                                      ref
                                          .read(commentsServiceProvider)
                                          .addComment(
                                            videoId: videoId,
                                            uid: currentUser.uid,
                                            text: _replyController.text,
                                            parentCommentId: comment.comment.id,
                                          );
                                      Navigator.pop(context);
                                    }
                                  },
                                  child: const Text('Reply'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: const Text('Reply'),
                      ),
                  ],
                ),
              ),
            ],
          ),
          if (comment.replies.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 52.0, top: 8.0),
              child: Column(
                children: comment.replies
                    .map((reply) =>
                        CommentTile(comment: reply, videoId: videoId))
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }
}
