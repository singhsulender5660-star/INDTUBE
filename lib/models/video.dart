import 'package:cloud_firestore/cloud_firestore.dart';

class Video {
  final String id;
  final String uid;
  final String title;
  final String lowercaseTitle; // For case-insensitive search
  final String videoUrl;
  final String thumbnailUrl;
  final int likes;
  final List<String> likedBy; // List of user IDs who liked the video
  final String videoType; // 'short' or 'long'
  final Timestamp timestamp;

  Video({
    required this.id,
    required this.uid,
    required this.title,
    required this.videoUrl,
    required this.thumbnailUrl,
    required this.likes,
    required this.likedBy,
    required this.videoType,
    required this.lowercaseTitle,
  }) : timestamp = Timestamp.now();

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      id: json['id'],
      uid: json['uid'],
      title: json['title'],
      videoUrl: json['videoUrl'],
      thumbnailUrl: json['thumbnailUrl'],
      likes: json['likes'],
      likedBy: List<String>.from(json['likedBy'] ?? []),
      videoType: json['videoType'],
      lowercaseTitle: json['lowercaseTitle'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uid': uid,
      'title': title,
      'videoUrl': videoUrl,
      'thumbnailUrl': thumbnailUrl,
      'likes': likes,
      'likedBy': likedBy,
      'videoType': videoType,
      'timestamp': timestamp,
      'lowercaseTitle': lowercaseTitle,
    };
  }
}
