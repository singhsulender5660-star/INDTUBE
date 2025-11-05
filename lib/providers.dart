import 'package:firebase_auth/firebase_auth.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/comment_with_user.dart';
import 'package:myapp/models/user_profile.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/services/comments_service.dart';
import 'package:myapp/services/firestore_service.dart';
import 'package:myapp/services/follow_service.dart';
import 'package:myapp/services/storage_service.dart';

final firebaseAuthProvider =
    Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final storageServiceProvider =
    Provider<StorageService>((ref) => StorageService());

final firestoreServiceProvider =
    Provider<FirestoreService>((ref) => FirestoreService());

final commentsServiceProvider = Provider<CommentsService>(
    (ref) => CommentsService(ref.watch(firestoreServiceProvider)));

final followServiceProvider = Provider<FollowService>((ref) => FollowService());

// Provider to get user info
final userProfileProvider =
    StreamProvider.family<UserProfile, String>((ref, userId) {
  return ref.watch(firestoreServiceProvider).getUser(userId);
});

final commentsWithUsersProvider =
    StreamProvider.family<List<CommentWithUser>, String>((ref, videoId) {
  final commentsStream =
      ref.watch(commentsServiceProvider).getComments(videoId);

  return commentsStream.asyncMap((comments) async {
    final userFutures = comments.map((comment) {
      return ref.watch(userProfileProvider(comment.uid).future);
    }).toList();

    final users = await Future.wait(userFutures);
    final usersMap = {for (var user in users) user.uid: user};

    final commentWithUserFutures = comments.map((comment) async {
      final user = usersMap[comment.uid];
      if (user == null) {
        return null;
      }

      final replyFutures = comment.replies.map((reply) async {
        final replyUser =
            await ref.watch(userProfileProvider(reply.uid).future);
        return CommentWithUser(comment: reply, user: replyUser);
      }).toList();

      final replies = await Future.wait(replyFutures);

      return CommentWithUser(comment: comment, user: user, replies: replies);
    }).toList();

    final results = await Future.wait(commentWithUserFutures);
    return results.where((c) => c != null).cast<CommentWithUser>().toList();
  });
});
