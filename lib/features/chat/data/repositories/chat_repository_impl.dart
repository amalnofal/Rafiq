import 'package:dio/dio.dart';
import 'package:rafiq/core/error/failure.dart';
import 'package:rafiq/core/network/dio_client.dart';
import 'package:rafiq/features/chat/data/datasources/chat_local_data_source.dart';
import 'package:rafiq/features/chat/data/datasources/chat_realtime_data_source.dart';
import 'package:rafiq/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:rafiq/features/chat/data/models/conversation_model.dart';
import 'package:rafiq/features/chat/data/models/message_model.dart';
import 'package:rafiq/features/chat/domain/entities/conversation_entity.dart';
import 'package:rafiq/features/chat/domain/entities/message_entity.dart';
import 'package:rafiq/features/chat/domain/repositories/chat_repository.dart';

class ChatRepositoryImpl implements ChatRepository {
  ChatRepositoryImpl(this._remote, this._local, this._realtime);

  final ChatRemoteDataSource _remote;
  final ChatLocalDataSource _local;
  final ChatRealtimeDataSource _realtime;

  // ---------- History ----------

  @override
  Future<List<ConversationEntity>> getConversations() {
    return _guard(() async {
      final raw = await _remote.getConversations();
      final items = raw.map(ConversationModel.fromJson).toList();
      await _local.writeConversations(items.map((c) => c.toJson()).toList());
      return items;
    });
  }

  @override
  List<ConversationEntity> getCachedConversations() {
    try {
      return _local.readConversations().map(ConversationModel.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<List<MessageEntity>> getMessages(String otherUserId) {
    return _guard(() async {
      final raw = await _remote.getMessages(otherUserId);
      final items = raw.map(MessageModel.fromJson).toList();
      await _local.writeMessages(
        otherUserId,
        items.map((m) => m.toJson()).toList(),
      );
      return items;
    });
  }

  @override
  List<MessageEntity> getCachedMessages(String otherUserId) {
    try {
      return _local.readMessages(otherUserId).map(MessageModel.fromJson).toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<bool> isUserOnline(String userId) =>
      _guard(() => _remote.isUserOnline(userId));

  // ---------- Real time ----------

  @override
  Stream<MessageEntity> get incomingMessages =>
      _realtime.messages.map(MessageModel.fromJson);

  @override
  Stream<({String userId, bool isOnline})> get presenceChanges =>
      _realtime.presence;

  @override
  Stream<({String userId, bool isTyping})> get typingChanges =>
      _realtime.typing;

  @override
  Future<void> connect() async {
    try {
      await _realtime.connect();
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  @override
  Future<void> disconnect() => _realtime.disconnect();

  @override
  Future<void> sendMessage(String otherUserId, String content) async {
    try {
      await _realtime.send('SendMessage', [otherUserId, content]);
    } catch (_) {
      throw const NetworkFailure();
    }
  }

  @override
  Future<void> sendTyping(String otherUserId, bool isTyping) async {
    try {
      await _realtime.send('Typing', [otherUserId, isTyping]);
    } catch (_) {
      // Typing is best effort.
    }
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw e.toFailure();
    }
  }
}
