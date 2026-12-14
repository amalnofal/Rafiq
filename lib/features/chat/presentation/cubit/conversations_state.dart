part of 'conversations_cubit.dart';

class ConversationsState extends Equatable {
  const ConversationsState({
    this.conversations = const [],
    this.isLoading = false,
    this.errorKey,
    this.onlineUsers = const {},
    this.typingUsers = const {},
  });

  final List<ConversationEntity> conversations;

  /// The inbox is loading and there is nothing to show yet.
  final bool isLoading;

  /// Set when the load failed and there is nothing to show.
  final String? errorKey;

  final Set<String> onlineUsers;
  final Set<String> typingUsers;

  ConversationsState copyWith({
    List<ConversationEntity>? conversations,
    bool? isLoading,
    String? errorKey,
    bool clearError = false,
    Set<String>? onlineUsers,
    Set<String>? typingUsers,
  }) => ConversationsState(
    conversations: conversations ?? this.conversations,
    isLoading: isLoading ?? this.isLoading,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
    onlineUsers: onlineUsers ?? this.onlineUsers,
    typingUsers: typingUsers ?? this.typingUsers,
  );

  @override
  List<Object?> get props => [
    conversations,
    isLoading,
    errorKey,
    onlineUsers,
    typingUsers,
  ];
}
