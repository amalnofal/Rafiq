import 'package:rafiq/features/community/domain/entities/post_entity.dart';
import 'package:rafiq/features/profile/data/models/user_model.dart';

class PostModel extends PostEntity {
  const PostModel({
    required super.id,
    required super.userId,
    required super.user,
    required super.text,
    required super.createdAt,
    super.categories,
    super.media,
    super.likesCount,
    super.commentsCount,
    super.isLiked,
  });

  factory PostModel.fromEntity(PostEntity post) {
    return PostModel(
      id: post.id,
      userId: post.userId,
      user: post.user,
      text: post.text,
      createdAt: post.createdAt,
      categories: post.categories,
      media: post.media,
      likesCount: post.likesCount,
      commentsCount: post.commentsCount,
      isLiked: post.isLiked,
    );
  }

  factory PostModel.fromMap(Map<String, dynamic> map) {
    final rawMedia = map['media'];
    var media = <PostMedia>[];
    if (rawMedia is List && rawMedia.isNotEmpty) {
      media = rawMedia
          .map((m) => _mediaFromMap(Map<String, dynamic>.from(m as Map)))
          .toList();
    } else if (map['imageUrl'] != null) {
      // Old posts have a single image.
      media = [PostMedia(id: map['mediaId'] ?? 0, url: map['imageUrl'])];
    }

    final userId = map['userID']?.toString() ?? map['userId']?.toString() ?? '';

    return PostModel(
      id: map['postID']?.toString() ?? map['id']?.toString() ?? '',
      userId: userId,
      user: map['user'] != null
          ? UserModel.fromJson(Map<String, dynamic>.from(map['user'] as Map))
          : UserModel(
              id: userId.isEmpty ? 'unknown' : userId,
              firstName: map['userFullName'] ?? map['userName'] ?? 'مستخدم',
              lastName: '',
              email: '',
              role: UserType.petOwner,
              photoUrl: map['userProfileImage']?.toString(),
            ),
      text: map['contentText'] ?? map['text'] ?? '',
      createdAt: _parseDate(map['timestamp'] ?? map['createdAt']),
      media: media,
      likesCount: map['totalLikes']?.toInt() ?? map['likesCount']?.toInt() ?? 0,
      commentsCount:
          map['totalComments']?.toInt() ?? map['commentsCount']?.toInt() ?? 0,
      isLiked: map['isLiked'] ?? map['IsLiked'] ?? false,
    );
  }

  /// Used for the feed cache. Read back with [PostModel.fromMap].
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'user': UserModel.fromEntity(user).toJson(),
      'text': text,
      'createdAt': createdAt.toIso8601String(),
      'media': media.map((e) => {'id': e.id, 'url': e.url}).toList(),
      'likesCount': likesCount,
      'commentsCount': commentsCount,
      'isLiked': isLiked,
    };
  }
}

PostMedia _mediaFromMap(Map<String, dynamic> map) {
  return PostMedia(
    id: map['mediaID'] ?? map['id'] ?? 0,
    url: map['mediaURL'] ?? map['url'] ?? map['fileUrl'] ?? '',
  );
}

DateTime _parseDate(dynamic value) {
  if (value == null) return DateTime.now();
  var text = value.toString();
  if (!text.endsWith('Z') && !text.contains('+')) text = '${text}Z';
  return DateTime.parse(text).toLocal();
}
