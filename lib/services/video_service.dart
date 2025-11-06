import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/models/video.dart';

class VideoService {
  final FirebaseFirestore _firestore;

  VideoService(this._firestore);

  Future<List<Video>> getVideoFeed() async {
    final snapshot = await _firestore.collection('videos').get();
    return snapshot.docs.map((doc) => Video.fromJson(doc.data())).toList();
  }
}
