import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:myapp/models/user_profile.dart';
import 'package:myapp/providers.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  final UserProfile profile;

  const EditProfilePage({super.key, required this.profile});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  late final TextEditingController _bioController;
  File? _image;

  @override
  void initState() {
    super.initState();
    _bioController = TextEditingController(text: widget.profile.bio);
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    final user = ref.read(firebaseAuthProvider).currentUser;
    if (user == null) return;

    String? profilePictureUrl = widget.profile.profilePictureUrl;

    if (_image != null) {
      profilePictureUrl = await ref
          .read(storageServiceProvider)
          .uploadProfilePicture(user.uid, _image!);
    }

    final updatedProfile = widget.profile.copyWith(
      bio: _bioController.text,
      profilePictureUrl: profilePictureUrl,
    );

    await ref.read(firestoreServiceProvider).updateUserProfile(updatedProfile);

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveProfile,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: _image != null
                    ? FileImage(_image!)
                    : (widget.profile.profilePictureUrl != null
                        ? NetworkImage(widget.profile.profilePictureUrl!)
                        : const AssetImage('assets/default_profile.png')) as ImageProvider,
                child: const Icon(Icons.camera_alt, color: Colors.white70),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _bioController,
              decoration: const InputDecoration(
                labelText: 'Bio',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
      ),
    );
  }
}
