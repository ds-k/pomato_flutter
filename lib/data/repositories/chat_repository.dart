import 'package:dio/dio.dart';

import '../../core/api_client.dart';
import '../models/chat.dart';

abstract class IChatRepository {
  Future<List<ChatRoomSummary>> rooms();
  Future<int> unreadCount();
  Future<ChatRoomDetail> open(String projectId);
  Future<ChatRoomDetail> room(String roomId);
  Future<List<ChatMessage>> messages(String roomId, {String? after, String? before});
  Future<ChatMessage> send(String roomId, String content);
}

class ChatRepository implements IChatRepository {
  ChatRepository(this._dio);
  final Dio _dio;

  Future<T> _run<T>(Future<T> Function() fn) async {
    try {
      return await fn();
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  @override
  Future<List<ChatRoomSummary>> rooms() => _run(() async {
        final res = await _dio.get('/chats');
        return (res.data as List).map((e) => ChatRoomSummary.fromJson(e as Map<String, dynamic>)).toList();
      });

  @override
  Future<int> unreadCount() => _run(() async {
        final res = await _dio.get('/chats/unread-count');
        return (res.data as Map<String, dynamic>)['count'] as int;
      });

  @override
  Future<ChatRoomDetail> open(String projectId) => _run(() async {
        final res = await _dio.post('/chats', data: {'projectId': projectId});
        return ChatRoomDetail.fromJson(res.data as Map<String, dynamic>);
      });

  @override
  Future<ChatRoomDetail> room(String roomId) => _run(() async {
        final res = await _dio.get('/chats/$roomId');
        return ChatRoomDetail.fromJson(res.data as Map<String, dynamic>);
      });

  @override
  Future<List<ChatMessage>> messages(String roomId, {String? after, String? before}) => _run(() async {
        final res = await _dio.get('/chats/$roomId/messages', queryParameters: {
          if (after != null) 'after': after,
          if (before != null) 'before': before,
        });
        return (res.data as List).map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
      });

  @override
  Future<ChatMessage> send(String roomId, String content) => _run(() async {
        final res = await _dio.post('/chats/$roomId/messages', data: {'content': content});
        return ChatMessage.fromJson(res.data as Map<String, dynamic>);
      });
}
