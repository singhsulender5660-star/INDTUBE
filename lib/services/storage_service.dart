import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

final storageServiceProvider = Provider((ref) => StorageService());

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadVideo(File videoFile, String videoId) async {
    final ref = _storage.ref().child('videos/$videoId.mp4');
    final uploadTask = ref.putFile(videoFile);
    final snapshot = await uploadTask.whenComplete(() {});
    return await snapshot.ref.getDownloadURL();
  }

  Future<String> uploadThumbnail(File videoFile, String videoId) async {
    final thumbnailBytes = await VideoThumbnail.thumbnailData(
      video: videoFile.path,
      imageFormat: ImageFormat.JPEG,
      quality: 25,
    );

    if (thumbnailBytes == null) {
      throw Exception('Could not generate thumbnail');
    }

    final ref = _storage.ref().child('thumbnails/$videoId.jpg');
    final uploadTask = ref.putData(thumbnailBytes);
    final snapshot = await uploadTask.whenComplete(() {});
    return await snapshot.ref.getDownloadURL();
  }
}
