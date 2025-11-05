import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myapp/models/comment.dart';
import 'package:myapp/models/comment_with_user.dart';
import 'package:myapp/models/user_profile.dart';

class CommentsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addComment(Comment comment) async {
    await _firestore.collection('comments').add(comment.toJson());
  }

  Stream<List<CommentWithUser>> getComments(String videoId) {
    return _firestore
        .collection('comments')
        .where('videoId', isEqualTo: videoId)
        .snapshots()
        .asyncMap((snapshot) async {
      final comments = snapshot.docs.map((doc) => Comment.fromJson(doc.data())).toList();
      final userIds = comments.map((comment) => comment.uid).toSet().toList();

      if (userIds.isEmpty) {
        return [];
      }

      final userDocs = await _firestore
          .collection('users')
          .where(FieldPath.documentId, whereIn: userIds)
          .get();

      final users = userDocs.docs.map((doc) => UserProfile.fromFirestore(doc)).toList();
      final userMap = {for (var user in users) user.uid: user};

      return comments.map((comment) {
        final user = userMap[comment.uid] ?? UserProfile(uid: comment.uid);
        return CommentWithUser(comment: comment, user: user);
      }).toList();
    });
  }
}
