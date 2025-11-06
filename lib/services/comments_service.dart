import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/models/comment.dart';
import 'package:uuid/uuid.dart';

class CommentsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = Uuid();

  // Post a comment
  Future<String> postComment(String videoId, String text, String uid) async {
    String res = "Some error occurred";
    try {
      if (text.isNotEmpty) {
        String commentId = _uuid.v1();
        _firestore
            .collection('videos')
            .doc(videoId)
            .collection('comments')
            .doc(commentId)
            .set(
              Comment(
                username: '', // This will be updated by a cloud function or fetched on client
                uid: uid,
                text: text,
                commentId: commentId,
                datePublished: DateTime.now(),
                likes: [],
                profilePhoto: '', // This will be updated by a cloud function or fetched on client
              ).toJson(),
            );
        res = 'success';
      } else {
        res = "Please enter text to comment";
      }
    } catch (err) {
      res = err.toString();
    }
    return res;
  }

  // Get comments for a video
  Stream<List<Comment>> getCommentsForVideo(String videoId) {
    return _firestore
        .collection('videos')
        .doc(videoId)
        .collection('comments')
        .orderBy('datePublished', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Comment.fromJson(doc.data()))
            .toList());
  }
  
  // Like a comment
  Future<void> likeComment(String videoId, String commentId, String uid, List likes) async {
    try {
      if (likes.contains(uid)) {
        await _firestore
            .collection('videos')
            .doc(videoId)
            .collection('comments')
            .doc(commentId)
            .update({
          'likes': FieldValue.arrayRemove([uid]),
        });
      } else {
        await _firestore
            .collection('videos')
            .doc(videoId)
            .collection('comments')
            .doc(commentId)
            .update({
          'likes': FieldValue.arrayUnion([uid]),
        });
      }
    } catch (e) {
      print(e.toString());
    }
  }
}