import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/user_profile.dart';
import 'package:myapp/models/video.dart';
import 'package:myapp/pages/edit_profile_page.dart';
import 'package:myapp/pages/login_page.dart';
import 'package:myapp/pages/video_player_page.dart';
import 'package:myapp/providers.dart';
import 'package:shimmer/shimmer.dart';

// Provider to get videos for a specific user
final userVideosProvider =
    StreamProvider.family<List<Video>, String>((ref, userId) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService
      .getVideos()
      .map((videos) => videos.where((video) => video.uid == userId).toList());
});

final isFollowingProvider = StateProvider.family<bool, String>((ref, userId) {
  final userProfile = ref.watch(userProfileProvider(userId));
  final currentUserId = ref.watch(authStateChangesProvider).asData?.value?.uid;
  return userProfile.asData?.value.followers.contains(currentUserId) ?? false;
});

class ProfilePage extends ConsumerWidget {
  final String userId;
  const ProfilePage({super.key, required this.userId});

  void _signOut(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginPage()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userProfile = ref.watch(userProfileProvider(userId));
    final userVideos = ref.watch(userVideosProvider(userId));
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: userProfile.when(
          data: (user) => Text(user.name ?? 'Profile', style: theme.textTheme.headlineMedium),
          loading: () => const Text('Profile'),
          error: (e, s) => const Text('Profile'),
        ),
        actions: [
          if (userId == currentUserId)
            IconButton(
              icon: const Icon(Icons.edit_note_rounded),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const EditProfilePage()),
              ),
              tooltip: 'Edit Profile',
            ),
          if (userId == currentUserId)
            IconButton(
              icon: const Icon(Icons.logout_rounded),
              onPressed: () => _signOut(context),
              tooltip: 'Sign Out',
            ),
        ],
      ),
      body: userProfile.when(
        data: (user) => NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: ProfileHeader(user: user, currentUserId: currentUserId),
            ),
          ],
          body: userVideos.when(
            data: (videos) => _buildVideoGrid(context, videos, theme),
            loading: () => _buildLoadingGrid(theme),
            error: (err, stack) => _buildErrorState(err, theme),
          ),
        ),
        loading: () => const ProfileLoadingSkeleton(),
        error: (err, stack) => _buildErrorState(err, theme),
      ),
    );
  }

  Widget _buildVideoGrid(BuildContext context, List<Video> videos, ThemeData theme) {
    if (videos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.videocam_off_outlined, size: 80, color: theme.colorScheme.secondary),
            const SizedBox(height: 20),
            Text('No Videos Yet', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text('Upload your first video to see it here!', textAlign: TextAlign.center),
          ],
        ),
      );
    }
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 2,
        mainAxisSpacing: 2,
      ),
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => VideoPlayerPage(video: video)),
          ),
          child: Image.network(video.thumbnailUrl, fit: BoxFit.cover),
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
          crossAxisCount: 3,
          crossAxisSpacing: 2,
          mainAxisSpacing: 2,
        ),
        itemCount: 9,
        itemBuilder: (context, index) => Container(color: theme.scaffoldBackgroundColor),
      ),
    );
  }

  Widget _buildErrorState(Object error, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 80, color: theme.colorScheme.error),
          const SizedBox(height: 20),
          Text('Something Went Wrong', style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.error)),
          const SizedBox(height: 8),
          const Text('We couldn\'t load the profile. Please try again later.', textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class ProfileHeader extends ConsumerWidget {
  final UserProfile user;
  final String? currentUserId;

  const ProfileHeader({super.key, required this.user, this.currentUserId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final followService = ref.read(followServiceProvider);
    final isFollowing = ref.watch(isFollowingProvider(user.uid));

    return Card(
      margin: const EdgeInsets.all(16.0),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
                  child: user.photoUrl == null ? const Icon(Icons.person, size: 40) : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name ?? 'No name', style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text(user.bio ?? 'No bio yet.', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildStatColumn('Followers', user.followers.length.toString(), theme),
                _buildStatColumn('Following', user.following.length.toString(), theme),
              ],
            ),
            if (currentUserId != null && user.uid != currentUserId)
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await followService.toggleFollow(currentUserId!, user.uid);
                    ref.refresh(isFollowingProvider(user.uid));
                    ref.refresh(userProfileProvider(user.uid));
                  },
                  icon: Icon(isFollowing ? Icons.check : Icons.add),
                  label: Text(isFollowing ? 'Following' : 'Follow'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isFollowing ? Colors.grey : theme.colorScheme.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value, ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

class ProfileLoadingSkeleton extends StatelessWidget {
  const ProfileLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Shimmer.fromColors(
      baseColor: theme.cardColor.withOpacity(0.5),
      highlightColor: theme.cardColor,
      child: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16.0),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      const CircleAvatar(radius: 40),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(width: 150, height: 24, color: Colors.black),
                            const SizedBox(height: 8),
                            Container(width: 200, height: 16, color: Colors.black),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Container(width: 60, height: 40, color: Colors.black),
                      Container(width: 60, height: 40, color: Colors.black),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 2,
                mainAxisSpacing: 2,
              ),
              itemCount: 9,
              itemBuilder: (context, index) => Container(color: Colors.black),
            ),
          ),
        ],
      ),
    );
  }
}
