import 'package:rafiq/features/chat/domain/entities/conversation_entity.dart';

class ConversationModel extends ConversationEntity {
  const ConversationModel({
    required super.otherUserId,
    required super.otherUserFirstName,
    required super.otherUserLastName,
    required super.lastMessageContent,
    required super.lastMessageSentAt,
    super.photoUrl,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    return ConversationModel(
      otherUserId: json['otherUserId']?.toString() ?? '',
      otherUserFirstName: json['otherUserFirstName'] ?? '',
      otherUserLastName: json['otherUserLastName'] ?? '',
      lastMessageContent: json['lastMessageContent'] ?? '',
      lastMessageSentAt: _parseDate(json['lastMessageSentAt']),
      photoUrl:
          json['otherUserProfilePhotoUrl'] ??
          json['photoUrl'] ??
          json['otherUserPhotoUrl'],
    );
  }

  factory ConversationModel.fromEntity(ConversationEntity c) {
    return ConversationModel(
      otherUserId: c.otherUserId,
      otherUserFirstName: c.otherUserFirstName,
      otherUserLastName: c.otherUserLastName,
      lastMessageContent: c.lastMessageContent,
      lastMessageSentAt: c.lastMessageSentAt,
      photoUrl: c.photoUrl,
    );
  }

  /// Used for the cache. Read back with [ConversationModel.fromJson].
  Map<String, dynamic> toJson() {
    return {
      'otherUserId': otherUserId,
      'otherUserFirstName': otherUserFirstName,
      'otherUserLastName': otherUserLastName,
      'lastMessageContent': lastMessageContent,
      'lastMessageSentAt': lastMessageSentAt.toUtc().toIso8601String(),
      'photoUrl': photoUrl,
    };
  }
}

DateTime _parseDate(dynamic value) {
  var text = value?.toString() ?? '';
  if (text.isEmpty) return DateTime.now();
  if (!text.endsWith('Z') && !text.contains('+')) text = '${text}Z';
  return DateTime.parse(text).toLocal();
}
