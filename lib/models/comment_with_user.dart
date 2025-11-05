import 'package:myapp/models/comment.dart';
import 'package:myapp/models/user_profile.dart';

class CommentWithUser {
  final Comment comment;
  final UserProfile user;

  CommentWithUser({required this.comment, required this.user});
}
