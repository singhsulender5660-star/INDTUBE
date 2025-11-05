import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/video.dart';
import 'package:myapp/providers.dart';
import 'package:myapp/widgets/reel_player.dart';
import 'package:shimmer/shimmer.dart';

final reelsProvider = StreamProvider.autoDispose<List<Video>>((ref) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getVideos(videoType: 'short');
});

final followingReelsProvider = StreamProvider.autoDispose<List<Video>>((ref) async* {
  final firestoreService = ref.watch(firestoreServiceProvider);
  final user = FirebaseAuth.instance.currentUser;

  if (user == null) {
    yield [];
    return;
  }

  final userProfile = await ref.watch(userProfileProvider(user.uid).future);
  final following = userProfile.following;

  if (following.isEmpty) {
    yield [];
    return;
  }

  yield* firestoreService.getVideos(videoType: 'short').map((videos) =>
      videos.where((video) => following.contains(video.uid)).toList());
});

class ReelsPage extends ConsumerStatefulWidget {
  const ReelsPage({super.key});

  @override
  ConsumerState<ReelsPage> createState() => _ReelsPageState();
}

class _ReelsPageState extends ConsumerState<ReelsPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          TabBarView(
            controller: _tabController,
            children: [
              _ReelsFeed(provider: reelsProvider),
              _ReelsFeed(provider: followingReelsProvider),
            ],
          ),
          _buildCustomTabBar(Theme.of(context)),
        ],
      ),
    );
  }

  Widget _buildCustomTabBar(ThemeData theme) {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 50.0),
        child: AnimatedBuilder(
          animation: _tabController,
          builder: (context, child) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildTab('For You', 0, theme),
                const SizedBox(width: 30),
                _buildTab('Following', 1, theme),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTab(String text, int index, ThemeData theme) {
    final isSelected = _tabController.index == index;
    return GestureDetector(
      onTap: () => _tabController.animateTo(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: theme.textTheme.titleLarge?.copyWith(
              color: isSelected ? Colors.white : Colors.white.withOpacity(0.7),
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          const SizedBox(height: 4),
          if (isSelected)
            Container(
              height: 2,
              width: 30,
              color: theme.colorScheme.primary,
            ),
        ],
      ),
    );
  }
}

class _ReelsFeed extends ConsumerWidget {
  final StreamProvider<List<Video>> provider;

  const _ReelsFeed({required this.provider});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reels = ref.watch(provider);
    final theme = Theme.of(context);

    return reels.when(
      data: (videos) {
        if (videos.isEmpty) {
          return _buildEmptyState(theme);
        }
        return PageView.builder(
          scrollDirection: Axis.vertical,
          itemCount: videos.length,
          itemBuilder: (context, index) {
            return ReelPlayer(video: videos[index]);
          },
        );
      },
      loading: () => _buildLoadingShimmer(theme),
      error: (e, s) => _buildErrorState(e, theme),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.movie_filter_outlined, size: 80, color: theme.colorScheme.secondary),
          const SizedBox(height: 20),
          Text(
            'No Reels Here',
            style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            'Follow creators or check back later!',
            style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white.withOpacity(0.8)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingShimmer(ThemeData theme) {
    return Shimmer.fromColors(
      baseColor: Colors.black,
      highlightColor: Colors.grey[900]!,
      child: Container(color: Colors.black),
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
            'We couldn\'t load the reels. Please try again later.',
            style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white.withOpacity(0.8)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
