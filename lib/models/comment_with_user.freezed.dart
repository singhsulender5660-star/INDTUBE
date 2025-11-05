// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'comment_with_user.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$CommentWithUser {
  Comment get comment => throw _privateConstructorUsedError;
  UserProfile get user => throw _privateConstructorUsedError;
  List<CommentWithUser> get replies => throw _privateConstructorUsedError;

  /// Create a copy of CommentWithUser
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $CommentWithUserCopyWith<CommentWithUser> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $CommentWithUserCopyWith<$Res> {
  factory $CommentWithUserCopyWith(
          CommentWithUser value, $Res Function(CommentWithUser) then) =
      _$CommentWithUserCopyWithImpl<$Res, CommentWithUser>;
  @useResult
  $Res call({Comment comment, UserProfile user, List<CommentWithUser> replies});

  $CommentCopyWith<$Res> get comment;
  $UserProfileCopyWith<$Res> get user;
}

/// @nodoc
class _$CommentWithUserCopyWithImpl<$Res, $Val extends CommentWithUser>
    implements $CommentWithUserCopyWith<$Res> {
  _$CommentWithUserCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of CommentWithUser
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? comment = null,
    Object? user = null,
    Object? replies = null,
  }) {
    return _then(_value.copyWith(
      comment: null == comment
          ? _value.comment
          : comment // ignore: cast_nullable_to_non_nullable
              as Comment,
      user: null == user
          ? _value.user
          : user // ignore: cast_nullable_to_non_nullable
              as UserProfile,
      replies: null == replies
          ? _value.replies
          : replies // ignore: cast_nullable_to_non_nullable
              as List<CommentWithUser>,
    ) as $Val);
  }

  /// Create a copy of CommentWithUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $CommentCopyWith<$Res> get comment {
    return $CommentCopyWith<$Res>(_value.comment, (value) {
      return _then(_value.copyWith(comment: value) as $Val);
    });
  }

  /// Create a copy of CommentWithUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserProfileCopyWith<$Res> get user {
    return $UserProfileCopyWith<$Res>(_value.user, (value) {
      return _then(_value.copyWith(user: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$CommentWithUserImplCopyWith<$Res>
    implements $CommentWithUserCopyWith<$Res> {
  factory _$$CommentWithUserImplCopyWith(_$CommentWithUserImpl value,
          $Res Function(_$CommentWithUserImpl) then) =
      __$$CommentWithUserImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({Comment comment, UserProfile user, List<CommentWithUser> replies});

  @override
  $CommentCopyWith<$Res> get comment;
  @override
  $UserProfileCopyWith<$Res> get user;
}

/// @nodoc
class __$$CommentWithUserImplCopyWithImpl<$Res>
    extends _$CommentWithUserCopyWithImpl<$Res, _$CommentWithUserImpl>
    implements _$$CommentWithUserImplCopyWith<$Res> {
  __$$CommentWithUserImplCopyWithImpl(
      _$CommentWithUserImpl _value, $Res Function(_$CommentWithUserImpl) _then)
      : super(_value, _then);

  /// Create a copy of CommentWithUser
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? comment = null,
    Object? user = null,
    Object? replies = null,
  }) {
    return _then(_$CommentWithUserImpl(
      comment: null == comment
          ? _value.comment
          : comment // ignore: cast_nullable_to_non_nullable
              as Comment,
      user: null == user
          ? _value.user
          : user // ignore: cast_nullable_to_non_nullable
              as UserProfile,
      replies: null == replies
          ? _value._replies
          : replies // ignore: cast_nullable_to_non_nullable
              as List<CommentWithUser>,
    ));
  }
}

/// @nodoc

class _$CommentWithUserImpl implements _CommentWithUser {
  const _$CommentWithUserImpl(
      {required this.comment,
      required this.user,
      final List<CommentWithUser> replies = const []})
      : _replies = replies;

  @override
  final Comment comment;
  @override
  final UserProfile user;
  final List<CommentWithUser> _replies;
  @override
  @JsonKey()
  List<CommentWithUser> get replies {
    if (_replies is EqualUnmodifiableListView) return _replies;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_replies);
  }

  @override
  String toString() {
    return 'CommentWithUser(comment: $comment, user: $user, replies: $replies)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$CommentWithUserImpl &&
            (identical(other.comment, comment) || other.comment == comment) &&
            (identical(other.user, user) || other.user == user) &&
            const DeepCollectionEquality().equals(other._replies, _replies));
  }

  @override
  int get hashCode => Object.hash(runtimeType, comment, user,
      const DeepCollectionEquality().hash(_replies));

  /// Create a copy of CommentWithUser
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$CommentWithUserImplCopyWith<_$CommentWithUserImpl> get copyWith =>
      __$$CommentWithUserImplCopyWithImpl<_$CommentWithUserImpl>(
          this, _$identity);
}

abstract class _CommentWithUser implements CommentWithUser {
  const factory _CommentWithUser(
      {required final Comment comment,
      required final UserProfile user,
      final List<CommentWithUser> replies}) = _$CommentWithUserImpl;

  @override
  Comment get comment;
  @override
  UserProfile get user;
  @override
  List<CommentWithUser> get replies;

  /// Create a copy of CommentWithUser
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$CommentWithUserImplCopyWith<_$CommentWithUserImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
