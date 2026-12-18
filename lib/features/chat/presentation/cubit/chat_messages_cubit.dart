import 'dart:developer';
import 'dart:async';
import 'package:rafiq/core/error/error_key.dart';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/chat/domain/entities/message_entity.dart';
import 'package:rafiq/features/chat/domain/repositories/chat_repository.dart';

part 'chat_messages_state.dart';

/// ONE chat with another user. It is created by the chat screen and closed
/// with it. Closing it does NOT close the shared real-time connection.
class ChatMessagesCubit extends Cubit<ChatMessagesState> {
  ChatMessagesCubit(
    this._repository, {
    required this.currentUserId,
    required this.otherUserId,
  }) : super(const ChatMessagesState()) {
    _subscriptions.addAll([
      _repository.incomingMessages
          .where((m) => m.senderId == otherUserId)
          .listen(_onMessage),
      _repository.presenceChanges
          .where((c) => c.userId == otherUserId)
          .listen((c) => emit(state.copyWith(isOtherUserOnline: c.isOnline))),
      _repository.typingChanges
          .where((c) => c.userId == otherUserId)
          .listen((c) => emit(state.copyWith(isOtherUserTyping: c.isTyping))),
    ]);
  }

  static const _typingPause = Duration(milliseconds: 1500);

  final ChatRepository _repository;
  final String currentUserId;
  final String otherUserId;

  final List<StreamSubscription<dynamic>> _subscriptions = [];
  Timer? _typingTimer;
  bool _typingSent = false;

  // Ignore emits after the cubit is closed.
  @override
  void emit(ChatMessagesState state) {
    if (!isClosed) super.emit(state);
  }

  /// Loads the messages. The cached messages are shown first. A failure keeps
  /// what is shown.
  Future<void> load() async {
    if (state.messages.isEmpty) {
      final cached = _repository.getCachedMessages(otherUserId);
      emit(
        state.copyWith(
          messages: cached,
          isLoading: cached.isEmpty,
          clearError: true,
        ),
      );
    } else {
      emit(state.copyWith(clearError: true));
    }

    try {
      final messages = await _repository.getMessages(otherUserId);
      emit(state.copyWith(messages: messages, isLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorKey: state.messages.isEmpty ? errorKeyOf(e) : null,
        ),
      );
      return;
    }

    // The online status is a nice extra: its failure is ignored.
    try {
      emit(
        state.copyWith(
          isOtherUserOnline: await _repository.isUserOnline(otherUserId),
        ),
      );
    } catch (e) {
      // The status stays "offline"; the chat itself works without it.
      log('[ChatMessagesCubit]: reading the online status failed: $e');
    }
  }

  /// Shows the message at once, then sends it. Returns null on success, or
  /// an error key (the message is removed again).
  Future<String?> send(String content) async {
    final message = MessageEntity(
      senderId: currentUserId,
      receiverId: otherUserId,
      content: content,
      sentAt: DateTime.now(),
    );
    emit(state.copyWith(messages: [...state.messages, message]));

    try {
      await _repository.connect();
      await _repository.sendMessage(otherUserId, content);
      return null;
    } catch (e) {
      emit(
        state.copyWith(
          messages: state.messages.where((m) => m != message).toList(),
        ),
      );
      return errorKeyOf(e);
    }
  }

  /// Call on every keystroke: tells the other user that I am typing, and that
  /// I stopped after a short pause.
  void notifyTyping() {
    if (!_typingSent) {
      _typingSent = true;
      _repository.sendTyping(otherUserId, true);
    }
    _typingTimer?.cancel();
    _typingTimer = Timer(_typingPause, () {
      _typingSent = false;
      _repository.sendTyping(otherUserId, false);
    });
  }

  void _onMessage(MessageEntity message) {
    emit(
      state.copyWith(
        messages: [...state.messages, message],
        isOtherUserTyping: false,
      ),
    );
  }

  @override
  Future<void> close() {
    _typingTimer?.cancel();
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
