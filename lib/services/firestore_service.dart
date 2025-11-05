import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:myapp/models/chat.dart';
import 'package:myapp/models/comment.dart';
import 'package:myapp/models/message.dart';
import 'package:myapp/models/user_profile.dart';
import 'package:myapp/models/video.dart';

final firestoreServiceProvider = Provider((ref) => FirestoreService());

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get a specific user
  Stream<UserProfile> getUser(String userId) {
    return _db
        .collection('users')
        .doc(userId)
        .snapshots()
        .map((snapshot) => UserProfile.fromJson(snapshot.data()!));
  }

  // Update a user profile
  Future<void> updateUserProfile(String userId, Map<String, dynamic> data) {
    return _db.collection('users').doc(userId).update(data);
  }

  // Get videos with optional search query and video type
  Stream<List<Video>> getVideos({
    String? searchQuery,
    String? videoType, // 'short' or 'long'
  }) {
    Query query = _db.collection('videos');

    if (searchQuery != null && searchQuery.isNotEmpty) {
      query = query.where('lowercaseTitle',
          isGreaterThanOrEqualTo: searchQuery.toLowerCase());
    }

    if (videoType != null) {
      query = query.where('videoType', isEqualTo: videoType);
    }

    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => Video.fromJson(doc.data() as Map<String, dynamic>))
        .toList());
  }

  // Add a new video
  Future<void> addVideo(Video video) {
    final videoJson = video.toJson();
    videoJson['lowercaseTitle'] = video.title.toLowerCase();
    return _db.collection('videos').doc(video.id).set(videoJson);
  }

  // Get a single video
  Stream<Video> getVideo(String videoId) {
    return _db.collection('videos').doc(videoId).snapshots().map(
        (snapshot) => Video.fromJson(snapshot.data() as Map<String, dynamic>));
  }

  // Toggle a like on a video
  Future<void> toggleLike(String videoId, String userId) {
    final docRef = _db.collection('videos').doc(videoId);

    return _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) {
        throw Exception("Video does not exist!");
      }

      final video = Video.fromJson(snapshot.data() as Map<String, dynamic>);
      final newLikedBy = List<String>.from(video.likedBy);
      int newLikes = video.likes;

      if (newLikedBy.contains(userId)) {
        newLikedBy.remove(userId);
        newLikes--;
      } else {
        newLikedBy.add(userId);
        newLikes++;
      }

      transaction.update(docRef, {'likes': newLikes, 'likedBy': newLikedBy});
    });
  }

  // Follow/Unfollow a user
  Future<void> toggleFollow(String userId, String followId) {
    final userRef = _db.collection('users').doc(userId);
    final followRef = _db.collection('users').doc(followId);

    return _db.runTransaction((transaction) async {
      final userSnapshot = await transaction.get(userRef);
      final followSnapshot = await transaction.get(followRef);

      if (!userSnapshot.exists || !followSnapshot.exists) {
        throw Exception("User does not exist!");
      }

      final userProfile = UserProfile.fromJson(userSnapshot.data()!);
      final followProfile = UserProfile.fromJson(followSnapshot.data()!);

      final newFollowing = List<String>.from(userProfile.following);
      final newFollowers = List<String>.from(followProfile.followers);

      if (newFollowing.contains(followId)) {
        newFollowing.remove(followId);
        newFollowers.remove(userId);
      } else {
        newFollowing.add(followId);
        newFollowers.add(userId);
      }

      transaction.update(userRef, {'following': newFollowing});
      transaction.update(followRef, {'followers': newFollowers});
    });
  }

  // Send a message
  Future<void> sendMessage(
      String senderId, String receiverId, String text) async {
    final timestamp = Timestamp.now();
    final message = Message(
      senderId: senderId,
      receiverId: receiverId,
      text: text,
      timestamp: timestamp,
    );

    List<String> ids = [senderId, receiverId];
    ids.sort();
    String chatRoomId = ids.join("_");

    await _db.collection('chats').doc(chatRoomId).set({
      'users': [senderId, receiverId],
      'lastActivity': timestamp,
    });

    await _db
        .collection('chats')
        .doc(chatRoomId)
        .collection('messages')
        .add(message.toMap());
  }

  // Get messages for a chat room
  Stream<List<Message>> getMessages(String userId, String otherUserId) {
    List<String> ids = [userId, otherUserId];
    ids.sort();
    String chatRoomId = ids.join("_");

    return _db
        .collection('chats')
        .doc(chatRoomId)
        .collection('messages')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Message.fromDocument(doc)).toList());
  }

  // Get chat list
  Stream<List<Chat>> getChatList(String userId) {
    return _db
        .collection('chats')
        .where('users', arrayContains: userId)
        .orderBy('lastActivity', descending: true)
        .snapshots()
        .asyncMap((snapshot) async {
      final chatFutures = snapshot.docs.map((chatDoc) async {
        final List<String> userIds = List<String>.from(chatDoc.data()['users']);
        final otherUserId =
            userIds.firstWhere((id) => id != userId, orElse: () => '');

        if (otherUserId.isEmpty) {
          return null;
        }

        final userDoc = await _db.collection('users').doc(otherUserId).get();
        if (!userDoc.exists) {
          return null;
        }
        final userProfile = UserProfile.fromJson(userDoc.data()!);

        final lastMessageSnapshot = await _db
            .collection('chats')
            .doc(chatDoc.id)
            .collection('messages')
            .orderBy('timestamp', descending: true)
            .limit(1)
            .get();

        String lastMessageText = 'No messages yet';
        DateTime lastMessageTimestamp =
            (chatDoc.data()['lastActivity'] as Timestamp).toDate();

        if (lastMessageSnapshot.docs.isNotEmpty) {
          final lastMessage =
              Message.fromDocument(lastMessageSnapshot.docs.first);
          lastMessageText = lastMessage.text;
          lastMessageTimestamp = lastMessage.timestamp.toDate();
        }

        return Chat(
          user: userProfile,
          lastMessage: lastMessageText,
          lastMessageTimestamp: lastMessageTimestamp,
        );
      }).toList();

      final chats = await Future.wait(chatFutures);
      return chats.where((chat) => chat != null).cast<Chat>().toList();
    });
  }

  // Get comments for a video
  Stream<List<Comment>> getComments(String videoId) {
  return _db
      .collection('videos')
      .doc(videoId)
      .collection('comments')
      .orderBy('timestamp', descending: true)
      .snapshots()
      .map((snapshot) {
    final comments = <Comment>[];
    final replies = <Comment>[];
    for (final doc in snapshot.docs) {
      final comment = Comment.fromJson(doc.data());
      if (comment.parentCommentId != null) {
        replies.add(comment);
      } else {
        comments.add(comment);
      }
    }
    for (final comment in comments) {
      comment.copyWith(replies: replies.where((reply) => reply.parentCommentId == comment.id).toList());
    }
    return comments;
  });
  }

  // Add a comment to a video
  Future<void> addComment(Comment comment) {
    return _db
        .collection('videos')
        .doc(comment.videoId)
        .collection('comments')
        .doc(comment.id)
        .set(comment.toJson());
  }

  // Update a comment
  Future<void> updateComment(Comment comment) {
    return _db
        .collection('videos')
        .doc(comment.videoId)
        .collection('comments')
        .doc(comment.id)
        .update(comment.toJson());
  }

  // Delete a comment
  Future<void> deleteComment(Comment comment) {
    return _db
        .collection('videos')
        .doc(comment.videoId)
        .collection('comments')
        .doc(comment.id)
        .delete();
  }
}
