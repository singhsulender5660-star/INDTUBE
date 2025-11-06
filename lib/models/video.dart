import 'package:freezed_annotation/freezed_annotation.dart';

part 'video.freezed.dart';
part 'video.g.dart';

@freezed
class Video with _$Video {
  const factory Video({
    required String videoUrl,
    required String uid,
    required String id,
    required List<String> likes,
    required int commentCount,
    required int shareCount,
    required String songName,
    required String caption,
    required String username,
    required String profilePhoto,
  }) = _Video;

  factory Video.fromJson(Map<String, dynamic> json) => _$VideoFromJson(json);
}
