import 'package:rafiq/features/chat/domain/entities/conversation_entity.dart';
import 'package:rafiq/features/chat/domain/entities/message_entity.dart';

/// Conversations, messages and the real-time connection.
/// Methods throw a `Failure` on error.
abstract class ChatRepository {
  // ---------- History (REST) ----------

  Future<List<ConversationEntity>> getConversations();

  /// The last cached inbox (empty if none).
  List<ConversationEntity> getCachedConversations();

  Future<List<MessageEntity>> getMessages(String otherUserId);

  /// The last cached messages of one chat (empty if none).
  List<MessageEntity> getCachedMessages(String otherUserId);

  Future<bool> isUserOnline(String userId);

  // ---------- Real time (SignalR) ----------

  /// Messages sent to me by other users.
  Stream<MessageEntity> get incomingMessages;

  /// A user went online (true) or offline (false).
  Stream<({String userId, bool isOnline})> get presenceChanges;

  /// A user started (true) or stopped (false) typing to me.
  Stream<({String userId, bool isTyping})> get typingChanges;

  /// Opens the connection. Does nothing if it is already open.
  Future<void> connect();

  Future<void> disconnect();

  Future<void> sendMessage(String otherUserId, String content);

  /// Best effort: a failure is ignored.
  Future<void> sendTyping(String otherUserId, bool isTyping);
}
