import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/main.dart';
import 'package:myapp/models/user_profile.dart';
import 'package:myapp/models/video.dart';
import 'package:myapp/pages/video_player_page.dart';
import 'package:myapp/providers.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:myapp/pages/login_page.dart';

// Provider to get videos for a specific user
final userVideosProvider = StreamProvider.family<List<Video>, String>((ref, userId) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.getVideos().map((videos) => videos.where((video) => video.uid == userId).toList());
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
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: userProfile.when(
          data: (user) => Text(user.name ?? 'Profile'),
          loading: () => const Text('Profile'),
          error: (e, s) => const Text('Profile'),
        ),
        actions: [
          IconButton(
            icon: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: 'Toggle Theme',
          ),
          IconButton(
            icon: const Icon(Icons.auto_mode),
            onPressed: () => themeProvider.setSystemTheme(),
            tooltip: 'Set System Theme',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _signOut(context),
            tooltip: 'Sign Out',
          ),
        ],
      ),
      body: Column(
        children: [
          userProfile.when(
            data: (user) => _buildUserInfo(context, user),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => const Center(child: Text('Error loading profile')),
          ),
          Expanded(
            child: userVideos.when(
              data: (videos) => _buildVideoGrid(context, videos),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => const Center(child: Text('Error loading videos')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfo(BuildContext context, UserProfile user) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
            child: user.photoUrl == null ? const Icon(Icons.person, size: 50) : null,
          ),
          const SizedBox(height: 16),
          Text(
            user.name ?? 'No name',
            style: Theme.of(context).textTheme.titleLarge,
            semanticsLabel: "User's name: ",
          ),
          Text(
            user.email ?? 'No email',
            style: Theme.of(context).textTheme.bodyMedium,
            semanticsLabel: "User's email: ",
          ),
        ],
      ),
    );
  }

  Widget _buildVideoGrid(BuildContext context, List<Video> videos) {
    if (videos.isEmpty) {
      return const Center(child: Text('No videos uploaded yet.'));
    }
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, // 3 videos per row
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => VideoPlayerPage(video: video)),
          ),
          child: Semantics(
            label: 'Video titled ',
            child: Image.network(video.thumbnailUrl, fit: BoxFit.cover),
          ),
        );
      },
    );
  }
}
