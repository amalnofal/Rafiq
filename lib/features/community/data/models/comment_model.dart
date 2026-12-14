import 'package:rafiq/features/community/domain/entities/comment_entity.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';

class CommentModel extends CommentEntity {
  const CommentModel({
    required super.id,
    required super.content,
    required super.createdAt,
    required super.user,
    super.isEdited,
    super.isMine,
  });

  factory CommentModel.fromEntity(CommentEntity comment) {
    return CommentModel(
      id: comment.id,
      content: comment.content,
      createdAt: comment.createdAt,
      user: comment.user,
      isEdited: comment.isEdited,
      isMine: comment.isMine,
    );
  }

  factory CommentModel.fromMap(Map<String, dynamic> map) {
    return CommentModel(
      id:
          map['commentID']?.toString() ??
          map['commentId']?.toString() ??
          map['id']?.toString() ??
          '',
      content: map['commentText'] ?? map['content'] ?? map['text'] ?? '',
      createdAt: _parseDate(map['timestamp'] ?? map['createdAt']),
      user: map['user'] != null
          ? UserModel.fromJson(Map<String, dynamic>.from(map['user'] as Map))
          : UserModel(
              id: map['userID']?.toString() ?? map['userId']?.toString() ?? '',
              firstName: map['userFullName'] ?? map['userName'] ?? 'مستخدم',
              lastName: '',
              email: '',
              role: UserType.petOwner,
              photoUrl:
                  map['userProfilePhotoUrl'] ??
                  map['userProfileImage'] ??
                  map['userPhotoUrl'],
            ),
      isEdited: map['isEdited'] ?? false,
      isMine: map['isMine'] ?? false,
    );
  }

  /// Used for the comments cache. Read back with [CommentModel.fromMap].
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'user': {
        'id': user.id,
        'firstName': user.firstName,
        'lastName': user.lastName,
        'userProfilePhotoUrl': user.photoUrl,
      },
      'isEdited': isEdited,
      'isMine': isMine,
    };
  }
}

DateTime _parseDate(dynamic value) {
  if (value == null) return DateTime.now();
  var text = value.toString();
  if (!text.endsWith('Z') && !text.contains('+')) text = '${text}Z';
  return DateTime.parse(text).toLocal();
}
