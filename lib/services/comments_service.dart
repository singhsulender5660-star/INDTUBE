import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/comment.dart';
import 'package:myapp/models/comment_with_user.dart';
import 'package:myapp/models/user_profile.dart';
import 'package:myapp/services/firestore_service.dart';
import 'package:uuid/uuid.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final commentsServiceProvider = Provider((ref) {
  return CommentsService(ref.watch(firestoreServiceProvider));
});

final commentsWithUsersProvider = StreamProvider.family<List<CommentWithUser>, String>((ref, videoId) {
  final commentsService = ref.watch(commentsServiceProvider);
  return commentsService.getCommentsWithUsers(videoId);
});

class CommentsService {
  final FirestoreService _firestoreService;
  final Uuid _uuid = Uuid();

  CommentsService(this._firestoreService);

  Stream<List<CommentWithUser>> getCommentsWithUsers(String videoId) {
    return _firestoreService.getComments(videoId).asyncMap((comments) async {
      final userFutures = comments.map((comment) {
        return _firestoreService.getUser(comment.uid).first;
      }).toList();

      final users = await Future.wait(userFutures);
      final usersMap = {for (var user in users) user.uid: user};

      return comments.map((comment) {
        return CommentWithUser(comment: comment, user: usersMap[comment.uid]!);
      }).toList();
    });
  }

  Future<void> addComment({
    required String videoId,
    required String uid,
    required String text,
    String? parentCommentId,
  }) async {
    final comment = Comment(
      id: _uuid.v4(),
      videoId: videoId,
      uid: uid,
      text: text,
      timestamp: Timestamp.now(),
      parentCommentId: parentCommentId,
    );
    await _firestoreService.addComment(comment);
  }

  Future<void> updateComment(Comment comment) async {
    await _firestoreService.updateComment(comment);
  }

  Future<void> deleteComment(Comment comment) async {
    await _firestoreService.deleteComment(comment);
  }
}
