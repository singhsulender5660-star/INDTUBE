import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:myapp/models/user_profile.dart';
import 'package:myapp/providers.dart';
import 'dart:io';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  File? _image;

  @override
  void initState() {
    super.initState();
    final userProfile = ref.read(userProfileProvider(ref.read(authServiceProvider).currentUser!.uid));
    userProfile.whenData((profile) {
      _nameController.text = profile.name ?? '';
      _bioController.text = profile.bio ?? '';
    });
  }

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.watch(authServiceProvider).currentUser!;

    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Profile', style: theme.textTheme.headlineMedium),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: () async {
              await ref.read(firestoreServiceProvider).updateUserProfile(
                    user.uid,
                    UserProfile(
                      uid: user.uid,
                      name: _nameController.text,
                      bio: _bioController.text,
                      photoUrl: ref.read(userProfileProvider(user.uid)).value?.photoUrl,
                      followers: ref.read(userProfileProvider(user.uid)).value?.followers ?? [],
                      following: ref.read(userProfileProvider(user.uid)).value?.following ?? [],
                    ),
                    _image,
                  );
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 60,
                backgroundImage: _image != null ? FileImage(_image!) : null,
                child: _image == null
                    ? const Icon(Icons.camera_alt, size: 50)
                    : null,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _bioController,
              decoration: const InputDecoration(labelText: 'Bio'),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }
}
