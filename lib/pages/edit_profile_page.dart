import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myapp/models/user_profile.dart';
import 'package:myapp/providers.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({Key? key}) : super(key: key);

  @override
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  late TextEditingController _nameController;
  late TextEditingController _usernameController;
  late TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    final userProfile = ref.read(userProfileProvider(ref.read(authServiceProvider).currentUser!.uid)).value;
    _nameController = TextEditingController(text: userProfile?.name ?? '');
    _usernameController = TextEditingController(text: userProfile?.username ?? '');
    _bioController = TextEditingController(text: userProfile?.bio ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authServiceProvider).currentUser!;
    final userProfile = ref.watch(userProfileProvider(user.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () {
              final updatedProfile = userProfile.value!.copyWith(
                name: _nameController.text,
                username: _usernameController.text,
                bio: _bioController.text,
              );
              ref.read(userProfileServiceProvider).updateUserProfile(updatedProfile);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextFormField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            TextFormField(
              controller: _bioController,
              decoration: const InputDecoration(labelText: 'Bio'),
            ),
          ],
        ),
      ),
    );
  }
}
