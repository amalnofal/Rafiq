class MessageEntity {
  const MessageEntity({
    required this.senderId,
    required this.receiverId,
    required this.content,
    required this.sentAt,
  });

  final String senderId;
  final String receiverId;
  final String content;
  final DateTime sentAt;
}
