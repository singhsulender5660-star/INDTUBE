import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/video.dart';
import 'package:myapp/providers.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LikeButton extends ConsumerWidget {
  final Video video;

  const LikeButton({super.key, required this.video});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final firestoreService = ref.watch(firestoreServiceProvider);
    final user = FirebaseAuth.instance.currentUser;

    // Use a ValueNotifier to manage the local state of likes
    final isLiked = ValueNotifier<bool>(video.likedBy.contains(user?.uid));
    final likeCount = ValueNotifier<int>(video.likes);

    return ValueListenableBuilder(
      valueListenable: isLiked,
      builder: (context, liked, child) {
        return ValueListenableBuilder(
          valueListenable: likeCount,
          builder: (context, count, child) {
            return Row(
              children: [
                IconButton(
                  icon: Icon(
                    liked ? Icons.favorite : Icons.favorite_border,
                    color: liked ? Colors.red : Colors.white,
                  ),
                  onPressed: () async {
                    if (user != null) {
                      // Immediately update the local state
                      isLiked.value = !isLiked.value;
                      if (isLiked.value) {
                        likeCount.value++;
                      } else {
                        likeCount.value--;
                      }

                      // Update the backend in the background
                      try {
                        await firestoreService.toggleLike(video.id, user.uid);
                      } catch (e) {
                        // If the backend update fails, revert the local state
                        isLiked.value = !isLiked.value;
                        if (isLiked.value) {
                          likeCount.value++;
                        } else {
                          likeCount.value--;
                        }
                        // Optionally, show an error message to the user
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('Error updating like status')),
                        );
                      }
                    } else {
                      // Handle the case where the user is not logged in
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Please log in to like videos')),
                      );
                    }
                  },
                ),
                Text(
                  count.toString(),
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
