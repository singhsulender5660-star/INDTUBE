import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:myapp/models/comment.dart';
import 'package:myapp/models/user_profile.dart';
import 'package:myapp/models/video.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/services/comments_service.dart';
import 'package:myapp/services/user_profile_service.dart';
import 'package:myapp/services/video_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final userProfileServiceProvider = Provider<UserProfileService>(
    (ref) => UserProfileService(ref.watch(firestoreProvider)));

final userProfileProvider = StreamProvider.family<UserProfile, String>(
    (ref, uid) => ref.watch(userProfileServiceProvider).userProfileStream(uid));

final videoServiceProvider = Provider<VideoService>(
    (ref) => VideoService(ref.watch(firestoreProvider)));

final videoFeedProvider = FutureProvider<List<Video>>(
    (ref) => ref.watch(videoServiceProvider).getVideoFeed());

final commentsServiceProvider = Provider<CommentsService>(
    (ref) => CommentsService(ref.watch(firestoreProvider)));

final commentsProvider = StreamProvider.family<List<Comment>, String>(
    (ref, videoId) => ref.watch(commentsServiceProvider).getComments(videoId));
