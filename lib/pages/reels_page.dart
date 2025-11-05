import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/video.dart';
import 'package:myapp/pages/video_player_page.dart';
import 'package:myapp/providers.dart';

final reelsProvider = FutureProvider<List<Video>>((ref) async {
  final firestoreService = ref.watch(firestoreServiceProvider);
  // Fetch only short videos for the reels
  return await firestoreService.getVideos(videoType: 'short').first;
});

class ReelsPage extends ConsumerWidget {
  const ReelsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reels = ref.watch(reelsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Reels')),
      body: reels.when(
        data: (videos) {
          if (videos.isEmpty) {
            return const Center(child: Text('No reels available.'));
          }
          return PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final video = videos[index];
              return VideoPlayerPage(video: video);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }
}
