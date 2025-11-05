import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/comment.dart';
import 'package:myapp/models/comment_with_user.dart';
import 'package:myapp/providers.dart';
import 'package:myapp/widgets/comment_tile.dart';
import 'package:uuid/uuid.dart';

class CommentPage extends ConsumerStatefulWidget {
  final String videoId;

  const CommentPage({super.key, required this.videoId});

  @override
  _CommentPageState createState() => _CommentPageState();
}

class _CommentPageState extends ConsumerState<CommentPage> {
  final TextEditingController _commentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final comments = ref.watch(commentsWithUserProvider(widget.videoId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comments'),
      ),
      body: Column(
        children: [
          Expanded(
            child: comments.when(
              data: (commentList) {
                return ListView.builder(
                  itemCount: commentList.length,
                  itemBuilder: (context, index) {
                    final commentWithUser = commentList[index];
                    return CommentTile(commentWithUser: commentWithUser);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) =>
                  Center(child: Text('Error: $error')),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _commentController,
                    decoration: const InputDecoration(
                      hintText: 'Add a comment...',
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: () async {
                    final user = ref.read(firebaseAuthProvider).currentUser;
                    if (user != null && _commentController.text.isNotEmpty) {
                      final comment = Comment(
                        id: const Uuid().v4(),
                        uid: user.uid,
                        videoId: widget.videoId,
                        text: _commentController.text,
                        timestamp: DateTime.now(),
                      );
                      await ref.read(commentsServiceProvider).addComment(comment);
                      _commentController.clear();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

final commentsWithUserProvider =
    StreamProvider.autoDispose.family<List<CommentWithUser>, String>((ref, videoId) {
  return ref.watch(commentsServiceProvider).getComments(videoId);
});
