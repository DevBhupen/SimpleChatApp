import 'package:dio/dio.dart';
import '../../../../core/network/api_client.dart';

class ChatApi {
  final ApiClient _client;
  ChatApi(this._client);

  Future<Response<dynamic>> loadConversations({int page = 1, int limit = 20}) {
    return _client.get('/conversations', query: {'page': page, 'limit': limit});
  }

  Future<Response<dynamic>> loadMessages(
    String conversationId, {
    String? beforeId,
    int limit = 30,
  }) {
    return _client.get(
      '/conversations/$conversationId/messages',
      query: {if (beforeId != null) 'beforeId': beforeId, 'limit': limit},
    );
  }

  Future<Response<dynamic>> sendMessage(
    String conversationId,
    Map<String, dynamic> payload,
  ) {
    return _client.post(
      '/conversations/$conversationId/messages',
      data: payload,
    );
  }

  Future<Response<dynamic>> searchUsers(String query, {int limit = 20}) {
    return _client.get('/users/search', query: {'q': query, 'limit': limit});
  }
}
