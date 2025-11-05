// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CommentImpl _$$CommentImplFromJson(Map<String, dynamic> json) =>
    _$CommentImpl(
      id: json['id'] as String,
      uid: json['uid'] as String,
      videoId: json['videoId'] as String,
      text: json['text'] as String,
      timestamp: const TimestampConverter().fromJson(json['timestamp']),
      parentCommentId: json['parentCommentId'] as String?,
      replies: (json['replies'] as List<dynamic>?)
              ?.map((e) => Comment.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$CommentImplToJson(_$CommentImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'uid': instance.uid,
      'videoId': instance.videoId,
      'text': instance.text,
      'timestamp': const TimestampConverter().toJson(instance.timestamp),
      'parentCommentId': instance.parentCommentId,
      'replies': instance.replies,
    };
