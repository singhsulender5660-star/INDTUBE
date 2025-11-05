import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/video.dart';
import 'package:myapp/pages/video_player_page.dart';
import 'package:myapp/providers.dart';

final shortVideosProvider = StreamProvider.autoDispose<List<Video>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getVideos(videoType: 'short');
});

class ShortsPage extends ConsumerWidget {
  const ShortsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final videosAsync = ref.watch(shortVideosProvider);

    return Scaffold(
      body: videosAsync.when(
        data: (videos) {
          if (videos.isEmpty) {
            return const Center(child: Text('No shorts available.'));
          }
          return PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final video = videos[index];
              return VideoPlayerPage(video: video, isShort: true);
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
