part of 'chat_messages_cubit.dart';

class ChatMessagesState extends Equatable {
  const ChatMessagesState({
    this.messages = const [],
    this.isLoading = true,
    this.errorKey,
    this.isOtherUserOnline = false,
    this.isOtherUserTyping = false,
  });

  /// Oldest first.
  final List<MessageEntity> messages;

  /// The first load is running and there is nothing to show yet.
  final bool isLoading;

  /// Set when the load failed and there is nothing to show.
  final String? errorKey;

  final bool isOtherUserOnline;
  final bool isOtherUserTyping;

  ChatMessagesState copyWith({
    List<MessageEntity>? messages,
    bool? isLoading,
    String? errorKey,
    bool clearError = false,
    bool? isOtherUserOnline,
    bool? isOtherUserTyping,
  }) => ChatMessagesState(
    messages: messages ?? this.messages,
    isLoading: isLoading ?? this.isLoading,
    errorKey: clearError ? null : (errorKey ?? this.errorKey),
    isOtherUserOnline: isOtherUserOnline ?? this.isOtherUserOnline,
    isOtherUserTyping: isOtherUserTyping ?? this.isOtherUserTyping,
  );

  @override
  List<Object?> get props => [
    messages,
    isLoading,
    errorKey,
    isOtherUserOnline,
    isOtherUserTyping,
  ];
}
