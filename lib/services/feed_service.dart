import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:myapp/models/video.dart';

class FeedService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<List<Video>> getFeed() async {
    final currentUser = _auth.currentUser;
    if (currentUser == null) {
      return [];
    }

    final userDoc = await _firestore.collection('users').doc(currentUser.uid).get();
    final following = List<String>.from(userDoc.data()?['following'] ?? []);

    if (following.isEmpty) {
      return [];
    }

    final videosQuery = await _firestore
        .collectionGroup('videos')
        .where('uid', whereIn: following)
        .orderBy('timestamp', descending: true)
        .get();

    return videosQuery.docs.map((doc) => Video.fromJson(doc.data())).toList();
  }
}
