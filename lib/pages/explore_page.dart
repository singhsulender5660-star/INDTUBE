import 'dart:async';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/video.dart';
import 'package:myapp/pages/video_player_page.dart';
import 'package:myapp/providers.dart';
import 'package:shimmer/shimmer.dart';

// Debounced search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

final debouncedSearchQueryProvider = Provider<String>((ref) {
  final searchQuery = ref.watch(searchQueryProvider);
  final debouncedQuery = ref.state;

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
  final searchQuery = ref.watch(debouncedSearchQueryProvider);

  final allVideosStream = firestoreService.getVideos(videoType: 'long');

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
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Explore', style: theme.textTheme.headlineLarge),
        backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildSearchBar(theme),
          Expanded(
            child: longVideos.when(
              data: (videos) {
                if (videos.isEmpty) {
                  return _buildEmptyState(theme);
                }
                return _buildVideoGrid(videos, theme);
              },
              loading: () => _buildLoadingGrid(theme),
              error: (error, stack) => _buildErrorState(error, theme),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search for amazing videos...',
          prefixIcon: Icon(Icons.search, color: theme.colorScheme.primary),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => _searchController.clear(),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.video_library_outlined, size: 80, color: theme.colorScheme.secondary),
          const SizedBox(height: 20),
          Text(
            'No Videos Found',
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Try searching for something else!',
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildVideoGrid(List<Video> videos, ThemeData theme) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.7,
      ),
      padding: const EdgeInsets.all(16.0),
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => VideoPlayerPage(video: video)),
          ),
          child: Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: Image.network(
                      video.thumbnailUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      loadingBuilder: (context, child, progress) =>
                          progress == null ? child : _buildLoadingShimmer(theme),
                      errorBuilder: (context, error, stack) =>
                          const Center(child: Icon(Icons.error)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    video.title,
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLoadingGrid(ThemeData theme) {
    return Shimmer.fromColors(
      baseColor: theme.cardColor.withOpacity(0.5),
      highlightColor: theme.cardColor,
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.7,
        ),
        padding: const EdgeInsets.all(16.0),
        itemCount: 6,
        itemBuilder: (context, index) => Card(
          child: Container(color: theme.scaffoldBackgroundColor),
        ),
      ),
    );
  }

  Widget _buildLoadingShimmer(ThemeData theme) {
    return Shimmer.fromColors(
      baseColor: theme.cardColor.withOpacity(0.5),
      highlightColor: theme.cardColor,
      child: Container(color: theme.scaffoldBackgroundColor),
    );
  }

  Widget _buildErrorState(Object error, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 80, color: theme.colorScheme.error),
          const SizedBox(height: 20),
          Text(
            'Something Went Wrong',
            style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.error),
          ),
          const SizedBox(height: 8),
          Text(
            'We couldn\'t load videos. Please try again later.',
            style: theme.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
