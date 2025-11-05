import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/user_profile.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:myapp/services/comments_service.dart';
import 'package:myapp/services/firestore_service.dart';
import 'package:myapp/services/storage_service.dart';

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);

final authStateChangesProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final storageServiceProvider = Provider<StorageService>((ref) => StorageService());

final firestoreServiceProvider = Provider<FirestoreService>((ref) => FirestoreService());

final commentsServiceProvider = Provider<CommentsService>((ref) => CommentsService());

// Provider to get user info
final userProfileProvider = StreamProvider.family<UserProfile, String>((ref, userId) {
  return ref.watch(firestoreServiceProvider).getUser(userId);
});
