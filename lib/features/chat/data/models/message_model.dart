import 'package:rafiq/features/chat/domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.senderId,
    required super.receiverId,
    required super.content,
    required super.sentAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      senderId:
          json['senderId']?.toString() ?? json['SenderId']?.toString() ?? '',
      receiverId:
          json['receiverId']?.toString() ??
          json['ReceiverId']?.toString() ??
          '',
      content: json['content'] ?? json['Content'] ?? '',
      sentAt: _parseDate(json['sentAt'] ?? json['SentAt']),
    );
  }

  factory MessageModel.fromEntity(MessageEntity m) {
    return MessageModel(
      senderId: m.senderId,
      receiverId: m.receiverId,
      content: m.content,
      sentAt: m.sentAt,
    );
  }

  /// Used for the cache. Read back with [MessageModel.fromJson].
  Map<String, dynamic> toJson() {
    return {
      'senderId': senderId,
      'receiverId': receiverId,
      'content': content,
      'sentAt': sentAt.toUtc().toIso8601String(),
    };
  }
}

DateTime _parseDate(dynamic value) {
  var text = value?.toString() ?? '';
  if (text.isEmpty) return DateTime.now();
  if (!text.endsWith('Z') && !text.contains('+')) text = '${text}Z';
  return DateTime.parse(text).toLocal();
}
