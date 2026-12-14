class ConversationEntity {
  const ConversationEntity({
    required this.otherUserId,
    required this.otherUserFirstName,
    required this.otherUserLastName,
    required this.lastMessageContent,
    required this.lastMessageSentAt,
    this.photoUrl,
  });

  final String otherUserId;
  final String otherUserFirstName;
  final String otherUserLastName;
  final String lastMessageContent;
  final DateTime lastMessageSentAt;
  final String? photoUrl;

  String get fullName => '$otherUserFirstName $otherUserLastName';

  ConversationEntity copyWith({
    String? lastMessageContent,
    DateTime? lastMessageSentAt,
  }) {
    return ConversationEntity(
      otherUserId: otherUserId,
      otherUserFirstName: otherUserFirstName,
      otherUserLastName: otherUserLastName,
      lastMessageContent: lastMessageContent ?? this.lastMessageContent,
      lastMessageSentAt: lastMessageSentAt ?? this.lastMessageSentAt,
      photoUrl: photoUrl,
    );
  }
}
