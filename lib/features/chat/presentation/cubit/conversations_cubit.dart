import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rafiq/features/chat/domain/entities/conversation_entity.dart';
import 'package:rafiq/features/chat/domain/entities/message_entity.dart';
import 'package:rafiq/features/chat/domain/repositories/chat_repository.dart';
import 'package:rafiq/features/chat/presentation/cubit/chat_error_key.dart';

part 'conversations_state.dart';

/// The inbox and who is online / typing. It is app-wide: it owns the
/// real-time connection, which is opened by [start] once the user is logged
/// in and closed by [clear] on logout.
class ConversationsCubit extends Cubit<ConversationsState> {
  ConversationsCubit(this._repository) : super(const ConversationsState());

  final ChatRepository _repository;
  final List<StreamSubscription<dynamic>> _subscriptions = [];

  // Ignore emits after the cubit is closed.
  @override
  void emit(ConversationsState state) {
    if (!isClosed) super.emit(state);
  }

  /// Starts listening and opens the connection. Safe to call many times:
  /// it listens once, and tries to connect again only if it is not connected.
  Future<void> start() async {
    if (_subscriptions.isEmpty) {
      _subscriptions.addAll([
        _repository.incomingMessages.listen(_onMessage),
        _repository.presenceChanges.listen(_onPresence),
        _repository.typingChanges.listen(_onTyping),
      ]);
    }
    try {
      await _repository.connect();
    } catch (_) {
      // The next start() tries again. The inbox still works over REST.
    }
  }

  /// Loads the inbox. The cached inbox is shown first when there is nothing
  /// yet. A failure keeps what is shown.
  Future<void> load() async {
    start();

    if (state.conversations.isEmpty) {
      final cached = _repository.getCachedConversations();
      emit(
        state.copyWith(
          conversations: cached,
          isLoading: cached.isEmpty,
          clearError: true,
        ),
      );
    } else {
      emit(state.copyWith(clearError: true));
    }

    try {
      final fetched = await _repository.getConversations();
      emit(state.copyWith(conversations: fetched, isLoading: false));
    } catch (e) {
      emit(
        state.copyWith(
          isLoading: false,
          errorKey: state.conversations.isEmpty ? chatErrorKey(e) : null,
        ),
      );
    }
  }

  /// Closes the connection and forgets everything (logout).
  Future<void> clear() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    _subscriptions.clear();
    emit(const ConversationsState());
    await _repository.disconnect();
  }

  void _onMessage(MessageEntity message) {
    final index = state.conversations.indexWhere(
      (c) => c.otherUserId == message.senderId,
    );
    // A chat that is not in the inbox yet: reload to get it.
    if (index == -1) {
      load();
      return;
    }

    final updated = state.conversations[index].copyWith(
      lastMessageContent: message.content,
      lastMessageSentAt: message.sentAt,
    );
    final next = List<ConversationEntity>.of(state.conversations)
      ..removeAt(index)
      ..insert(0, updated);
    emit(state.copyWith(conversations: next));
  }

  void _onPresence(({String userId, bool isOnline}) change) {
    final next = Set<String>.of(state.onlineUsers);
    change.isOnline ? next.add(change.userId) : next.remove(change.userId);
    emit(state.copyWith(onlineUsers: next));
  }

  void _onTyping(({String userId, bool isTyping}) change) {
    final next = Set<String>.of(state.typingUsers);
    change.isTyping ? next.add(change.userId) : next.remove(change.userId);
    emit(state.copyWith(typingUsers: next));
  }

  @override
  Future<void> close() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    return super.close();
  }
}
