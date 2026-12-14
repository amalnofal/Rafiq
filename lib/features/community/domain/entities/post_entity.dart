import 'package:rafiq/core/enums/post_category.dart';
import 'package:rafiq/features/profile/domain/entities/user_entity.dart';

class PostMedia {
  const PostMedia({required this.id, required this.url});

  final int id;
  final String url;

  bool get isVideo {
    final cleanUrl = url.toLowerCase().split('?').first;

    return cleanUrl.endsWith('.mp4') ||
        cleanUrl.endsWith('.mov') ||
        cleanUrl.endsWith('.avi') ||
        cleanUrl.endsWith('.mkv') ||
        url.toLowerCase().contains('.mp4');
  }
}

class PostEntity {
  const PostEntity({
    required this.id,
    required this.userId,
    required this.user,
    required this.text,
    required this.createdAt,
    this.categories = const [],
    this.media = const [],
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLiked = false,
    this.isUploading = false,
    this.isUploadFailed = false,
  });

  final String id;
  final String userId;
  final UserEntity user;
  final String text;
  final DateTime createdAt;
  final List<PostCategory> categories;
  final List<PostMedia> media;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;

  /// True while a local (temp) post is being uploaded.
  final bool isUploading;
  final bool isUploadFailed;

  /// Local posts that are not on the server yet use a `temp_` id.
  bool get isLocalOnly => id.startsWith('temp_');

  PostEntity copyWith({
    String? id,
    String? userId,
    UserEntity? user,
    String? text,
    DateTime? createdAt,
    List<PostCategory>? categories,
    List<PostMedia>? media,
    int? likesCount,
    int? commentsCount,
    bool? isLiked,
    bool? isUploading,
    bool? isUploadFailed,
  }) {
    return PostEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      user: user ?? this.user,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      categories: categories ?? this.categories,
      media: media ?? this.media,
      likesCount: likesCount ?? this.likesCount,
      commentsCount: commentsCount ?? this.commentsCount,
      isLiked: isLiked ?? this.isLiked,
      isUploading: isUploading ?? this.isUploading,
      isUploadFailed: isUploadFailed ?? this.isUploadFailed,
    );
  }
}
