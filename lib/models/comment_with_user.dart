import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:myapp/models/comment.dart';
import 'package:myapp/models/user_profile.dart';

part 'comment_with_user.freezed.dart';

@freezed
class CommentWithUser with _$CommentWithUser {
  const factory CommentWithUser({
    required Comment comment,
    required UserProfile user,
    @Default([]) List<CommentWithUser> replies,
  }) = _CommentWithUser;
}
