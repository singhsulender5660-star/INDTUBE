import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:video_compress/video_compress.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadVideo(File videoFile, String videoId) async {
    final ref = _storage.ref().child('videos/$videoId');
    final uploadTask = ref.putFile(videoFile);
    final snapshot = await uploadTask.whenComplete(() => null);
    return await snapshot.ref.getDownloadURL();
  }

  Future<String> uploadThumbnail(File videoFile, String videoId) async {
    final thumbnail = await VideoCompress.getByteThumbnail(
      videoFile.path,
      quality: 50, // lower quality for smaller size
      position: -1, // first frame
    );

    if (thumbnail == null) {
      throw Exception('Could not generate thumbnail');
    }

    final ref = _storage.ref().child('thumbnails/$videoId.jpg');
    final uploadTask = ref.putData(thumbnail);
    final snapshot = await uploadTask.whenComplete(() => null);
    return await snapshot.ref.getDownloadURL();
  }

  Future<String> uploadProfilePicture(File imageFile, String userId) async {
    final ref = _storage.ref().child('profile_pictures/$userId');
    final uploadTask = ref.putFile(imageFile);
    final snapshot = await uploadTask.whenComplete(() => null);
    return await snapshot.ref.getDownloadURL();
  }
}
