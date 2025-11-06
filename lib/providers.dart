import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myapp/models/comment.dart';
import 'package:myapp/models/comment_with_user.dart';
import 'package:myapp/models/user_profile.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/services/comments_service.dart';
import 'package:myapp/services/feed_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:myapp/services/user_profile_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final firestoreServiceProvider = Provider<UserProfileService>(
    (ref) => UserProfileService(FirebaseFirestore.instance));

final userProfileProvider = StreamProvider.family<UserProfile, String>((ref, uid) {
  final firestoreService = ref.watch(firestoreServiceProvider);
  return firestoreService.userProfileStream(uid);
});

final userProvider = StreamProvider.autoDispose<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

final commentsServiceProvider = Provider<CommentsService>((ref) => CommentsService());

final commentsProvider = StreamProvider.family<List<Comment>, String>((ref, videoId) {
  return ref.watch(commentsServiceProvider).getCommentsForVideo(videoId);
});

final commentWithUserProvider = StreamProvider.family<List<CommentWithUser>, String>((ref, videoId) {
  final commentsStream = ref.watch(commentsProvider(videoId));
  return commentsStream.asyncMap((comments) async {
    final userFutures = comments.map((comment) {
      return ref.watch(userProfileProvider(comment.uid).first);
    }).toList();

    final users = await Future.wait(userFutures);
    final commentsWithUsers = <CommentWithUser>[];
    for (var i = 0; i < comments.length; i++) {
      final comment = comments[i];
      final user = users[i];
      // A placeholder for replies, as we are not fetching them here.
      final replies = <CommentWithUser>[]; 
      commentsWithUsers.add(
          CommentWithUser(comment: comment, user: user, replies: replies));
    }
    return commentsWithUsers;
  });
});

final feedServiceProvider = Provider((ref) => FeedService());
