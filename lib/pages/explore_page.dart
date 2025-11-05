import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/video.dart';
import 'package:myapp/pages/video_player_page.dart';
import 'package:myapp/providers.dart';

// Debounced search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

final debouncedSearchQueryProvider = Provider<String>((ref) {
  final searchQuery = ref.watch(searchQueryProvider);
  final debouncedQuery = ref.state;

  // Clear any existing timer
  ref.onDispose(() {});

  // Set a new timer to update the debounced query after a delay
  final timer = Timer(const Duration(milliseconds: 500), () {
    ref.state = searchQuery;
  });

  ref.onDispose(() {
    timer.cancel();
  });

  return debouncedQuery;
});

// Provider to get and filter long videos
final longVideosProvider = StreamProvider.autoDispose<List<Video>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  final searchQuery = ref.watch(searchQueryProvider).state;

  // Get all long videos
  final allVideosStream = firestoreService.getVideos(videoType: 'long');

  // Filter videos based on the search query
  if (searchQuery.isEmpty) {
    return allVideosStream;
  } else {
    return allVideosStream.map((videos) => videos
        .where((video) =>
            video.title.toLowerCase().contains(searchQuery.toLowerCase()))
        .toList());
  }
});

class ExplorePage extends ConsumerStatefulWidget {
  const ExplorePage({super.key});

  @override
  ConsumerState<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends ConsumerState<ExplorePage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      ref.read(searchQueryProvider.notifier).state = _searchController.text;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final longVideos = ref.watch(longVideosProvider);

    return Scaffold(
      appBar: AppBar(
        title: Container(
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(20),
          ),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search long videos...',
              border: InputBorder.none,
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                      },
                    )
                  : null,
            ),
          ),
        ),
      ),
      body: longVideos.when(
        data: (videos) {
          if (videos.isEmpty) {
            return const Center(
              child: Text(
                'No videos found. Try a different search!',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }
          return GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8.0,
              mainAxisSpacing: 8.0,
              childAspectRatio: 0.75, // Adjust for better aspect ratio
            ),
            padding: const EdgeInsets.all(8.0),
            itemCount: videos.length,
            itemBuilder: (context, index) {
              final video = videos[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => VideoPlayerPage(video: video),
                    ),
                  );
                },
                child: Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      video.thumbnailUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(
                          child: CircularProgressIndicator(),
                        );
                      },
                    ),
                  ),
                ),
              );
            },
          );
        },
        loading: () => GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 8.0,
            mainAxisSpacing: 8.0,
            childAspectRatio: 0.75,
          ),
          padding: const EdgeInsets.all(8.0),
          itemCount: 6, // Placeholder count
          itemBuilder: (context, index) => Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: Colors.grey[300],
              ),
            ),
          ),
        ),
        error: (error, stackTrace) => Center(
          child: Text(
            'An error occurred: $error',
            style: const TextStyle(fontSize: 16, color: Colors.red),
          ),
        ),
      ),
    );
  }
}
