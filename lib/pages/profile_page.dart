import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myapp/pages/edit_profile_page.dart';
import 'package:myapp/providers.dart';
import 'package:myapp/services/auth_service.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authServiceProvider).currentUser!;
    final userProfile = ref.watch(userProfileProvider(user.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const EditProfilePage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authServiceProvider).signOut(),
          ),
        ],
      ),
      body: userProfile.when(
        data: (profile) => Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: profile.photoUrl != null
                  ? NetworkImage(profile.photoUrl!)
                  : null,
              child: profile.photoUrl == null
                  ? const Icon(Icons.person, size: 50)
                  : null,
            ),
            Text(profile.name ?? '', style: Theme.of(context).textTheme.titleLarge),
            Text(profile.username ?? '', style: Theme.of(context).textTheme.bodyMedium),
            Text(profile.bio ?? ''),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    Text(profile.followers.length.toString()),
                    const Text('Followers'),
                  ],
                ),
                Column(
                  children: [
                    Text(profile.following.length.toString()),
                    const Text('Following'),
                  ],
                ),
              ],
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
