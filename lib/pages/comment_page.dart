import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/comment_with_user.dart';
import 'package:myapp/services/comments_service.dart';
import 'package:myapp/widgets/comment_tile.dart';
import 'package:firebase_ai/firebase_ai.dart';

final summaryProvider = StateProvider<String?>((ref) => null);
final summaryLoadingProvider = StateProvider<bool>((ref) => false);

class CommentPage extends HookConsumerWidget {
  final String videoId;

  const CommentPage({super.key, required this.videoId});

  Future<void> summarizeComments(
      BuildContext context, WidgetRef ref, List<CommentWithUser> comments) async {
    ref.read(summaryLoadingProvider.notifier).state = true;
    final commentsText =
        comments.map((c) => '${c.user.userName}: ${c.comment.text}').join('\n');
    final prompt = 'Please summarize the following comments:\n$commentsText';

    final model = FirebaseVertexAI.instance.generativeModel(model: 'gemini-1.5-flash');
    try {
      final response = await model.generateContent([Content.text(prompt)]);
      ref.read(summaryProvider.notifier).state = response.text;
    } catch (e) {
      if (context.mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Summarization Error'),
            content: const Text(
                'Could not summarize comments. Please try again later.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    } finally {
      ref.read(summaryLoadingProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commentsStream = ref.watch(commentsWithUsersProvider(videoId));
    final commentController = TextEditingController();
    final currentUser = ref.watch(authStateChangesProvider).asData?.value;
    final summary = ref.watch(summaryProvider);
    final isLoading = ref.watch(summaryLoadingProvider);

    ref.listen<String?>(summaryProvider, (previous, next) {
      if (next != null && (previous != next)) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Comments Summary'),
            content: Text(next),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close'),
              ),
            ],
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Comments'),
        actions: [
          commentsStream.when(
            data: (comments) => comments.isNotEmpty
                ? Semantics(
                    button: true,
                    label: 'Summarize comments',
                    child: IconButton(
                      icon: const Icon(Icons.summarize),
                      onPressed: () => summarizeComments(context, ref, comments),
                    ),
                  )
                : const SizedBox.shrink(),
            loading: () => const SizedBox.shrink(),
            error: (err, stack) => const SizedBox.shrink(),
          )
        ],
      ),
      body: Column(
        children: [
          if (isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: Center(child: CircularProgressIndicator()),
            ),
          Expanded(
            child: commentsStream.when(
              data: (comments) {
                if (comments.isEmpty) {
                  return const Center(
                      child: Text('No comments yet. Be the first to comment!'));
                }
                return ListView.builder(
                  itemCount: comments.length,
                  itemBuilder: (context, index) {
                    final comment = comments[index];
                    return CommentTile(comment: comment, videoId: videoId);
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => Center(
                child: Semantics(
                  liveRegion: true,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, color: Colors.red, size: 50),
                      const SizedBox(height: 10),
                      const Text('Could not load comments.'),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (currentUser != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      textField: true,
                      label: 'Add a comment',
                      child: TextField(
                        controller: commentController,
                        decoration: const InputDecoration(
                          hintText: 'Add a comment...',
                        ),
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: 'Post comment',
                    child: IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: () async {
                        if (commentController.text.isNotEmpty) {
                          try {
                            await ref.read(commentsServiceProvider).addComment(
                                  videoId: videoId,
                                  uid: currentUser.uid,
                                  text: commentController.text,
                                );
                            commentController.clear();
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Failed to post comment.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
