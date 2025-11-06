import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/models/comment.dart';

class CommentsService {
  final FirebaseFirestore _firestore;

  CommentsService(this._firestore);

  Stream<List<Comment>> getComments(String videoId) {
    return _firestore
        .collection('videos')
        .doc(videoId)
        .collection('comments')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Comment.fromJson(doc.data())).toList());
  }
}
