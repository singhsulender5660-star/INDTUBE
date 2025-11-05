import 'package:cloud_firestore/cloud_firestore.dart';

class Comment {
  final String id;
  final String uid;
  final String videoId;
  final String text;
  final Timestamp timestamp;

  Comment({
    required this.id,
    required this.uid,
    required this.videoId,
    required this.text,
    required this.timestamp,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] as String,
      uid: json['uid'] as String,
      videoId: json['videoId'] as String,
      text: json['text'] as String,
      timestamp: json['timestamp'] as Timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uid': uid,
      'videoId': videoId,
      'text': text,
      'timestamp': timestamp,
    };
  }
}
