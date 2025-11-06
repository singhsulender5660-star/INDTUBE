// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'video.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$VideoImpl _$$VideoImplFromJson(Map<String, dynamic> json) => _$VideoImpl(
      videoUrl: json['videoUrl'] as String,
      uid: json['uid'] as String,
      id: json['id'] as String,
      likes: (json['likes'] as List<dynamic>).map((e) => e as String).toList(),
      commentCount: (json['commentCount'] as num).toInt(),
      shareCount: (json['shareCount'] as num).toInt(),
      songName: json['songName'] as String,
      caption: json['caption'] as String,
      username: json['username'] as String,
      profilePhoto: json['profilePhoto'] as String,
    );

Map<String, dynamic> _$$VideoImplToJson(_$VideoImpl instance) =>
    <String, dynamic>{
      'videoUrl': instance.videoUrl,
      'uid': instance.uid,
      'id': instance.id,
      'likes': instance.likes,
      'commentCount': instance.commentCount,
      'shareCount': instance.shareCount,
      'songName': instance.songName,
      'caption': instance.caption,
      'username': instance.username,
      'profilePhoto': instance.profilePhoto,
    };
