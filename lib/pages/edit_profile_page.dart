import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myapp/models/user_profile.dart';
import 'package:myapp/providers.dart';
import 'package:myapp/services/auth_service.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({Key? key}) : super(key: key);

  @override
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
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
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authServiceProvider).currentUser!;
    final userProfileAsyncValue = ref.watch(userProfileProvider(user.uid));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () async {
              if (_formKey.currentState!.validate()) {
                final updatedProfile = UserProfile(
                  uid: user.uid,
                  name: _nameController.text,
                  username: _usernameController.text,
                  bio: _bioController.text,
                  followers: userProfileAsyncValue.value?.followers ?? [],
                  following: userProfileAsyncValue.value?.following ?? [],
                  profilePictureUrl: userProfileAsyncValue.value?.profilePictureUrl,
                );
                await ref.read(firestoreServiceProvider).updateUserProfile(updatedProfile);
                Navigator.of(context).pop();
              }
            },
          ),
        ],
      ),
      body: userProfileAsyncValue.when(
        data: (userProfile) => Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your name';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _usernameController,
                  decoration: const InputDecoration(labelText: 'Username'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a username';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _bioController,
                  decoration: const InputDecoration(labelText: 'Bio'),
                  maxLines: 3,
                ),
              ],
            ),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }
}
