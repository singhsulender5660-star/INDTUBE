import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/comment.dart';
import 'package:myapp/models/video.dart';
import 'package:myapp/services/firestore_service.dart';
import 'package:myapp/widgets/video_player_widget.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class VideoPlayerPage extends ConsumerWidget {
  final Video video;

  const VideoPlayerPage({super.key, required this.video});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final commentsProvider = StreamProvider.autoDispose<List<Comment>>((ref) {
      return ref.watch(firestoreServiceProvider).getComments(video.id);
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(video.title),
      ),
      body: Column(
        children: [
          Expanded(
            child: VideoPlayerWidget(videoUrl: video.videoUrl, video: video),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton.icon(
              onPressed: () {
                _showCommentsSheet(context, ref, video.id, commentsProvider);
              },
              icon: const Icon(Icons.comment),
              label: const Text('Comments'),
            ),
          ),
        ],
      ),
    );
  }

  void _showCommentsSheet(BuildContext context, WidgetRef ref, String videoId, StreamProvider<List<Comment>> commentsProvider) {
    final textController = TextEditingController();
    final firestoreService = ref.read(firestoreServiceProvider);
    final user = FirebaseAuth.instance.currentUser;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            const Text('Comments', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Expanded(
              child: Consumer(
                builder: (context, ref, child) {
                  final comments = ref.watch(commentsProvider);
                  return comments.when(
                    data: (data) => ListView.builder(
                      controller: scrollController,
                      itemCount: data.length,
                      itemBuilder: (context, index) {
                        final comment = data[index];
                        return ListTile(
                          title: Text(comment.text),
                          subtitle: Text('by ${comment.uid}'), // In a real app, you would resolve the user's name
                        );
                      },
                    ),
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, s) => const Text('Error loading comments'),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: textController,
                      decoration: const InputDecoration(hintText: 'Add a comment...'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () async {
                      if (textController.text.isNotEmpty && user != null) {
                        final comment = Comment(
                          id: const Uuid().v4(),
                          uid: user.uid,
                          videoId: videoId,
                          text: textController.text,
                          timestamp: Timestamp.now(),
                        );
                        await firestoreService.addComment(comment);
                        textController.clear();
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
