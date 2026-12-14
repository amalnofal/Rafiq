import 'package:rafiq/features/profile/domain/entities/user_entity.dart';

class CommentEntity {
  const CommentEntity({
    required this.id,
    required this.content,
    required this.createdAt,
    required this.user,
    this.isEdited = false,
    this.isMine = false,
  });

  final String id;
  final String content;
  final DateTime createdAt;
  final UserEntity user;
  final bool isEdited;
  final bool isMine;

  CommentEntity copyWith({
    String? id,
    String? content,
    DateTime? createdAt,
    UserEntity? user,
    bool? isEdited,
    bool? isMine,
  }) {
    return CommentEntity(
      id: id ?? this.id,
      content: content ?? this.content,
      createdAt: createdAt ?? this.createdAt,
      user: user ?? this.user,
      isEdited: isEdited ?? this.isEdited,
      isMine: isMine ?? this.isMine,
    );
  }
}
