// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'comment.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CommentImpl _$$CommentImplFromJson(Map<String, dynamic> json) =>
    _$CommentImpl(
      uid: json['uid'] as String,
      text: json['text'] as String,
      commentId: json['commentId'] as String,
      datePublished: DateTime.parse(json['datePublished'] as String),
      likes: (json['likes'] as List<dynamic>).map((e) => e as String).toList(),
    );

Map<String, dynamic> _$$CommentImplToJson(_$CommentImpl instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'text': instance.text,
      'commentId': instance.commentId,
      'datePublished': instance.datePublished.toIso8601String(),
      'likes': instance.likes,
    };
