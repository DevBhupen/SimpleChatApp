import 'dart:async';

import 'package:chat_app/features/data/models/converstation.dart';
import 'package:collection/collection.dart';

import '../../../../core/network/ws_client.dart';
import '../../../../core/storage/local_store.dart';
import '../models/message.dart';
import '../remote/chat_api.dart';

class ChatRepository {
  final ChatApi api;
  final WsClient ws;
  final LocalStore store;

  StreamSubscription? _wsSub;

  ChatRepository({required this.api, required this.ws, required this.store}) {
    ws.connect();
    _wsSub = ws.stream.listen(_onWsEvent);
  }

  // --- Conversations ---
  Future<List<Conversation>> getConversations({bool refresh = false}) async {
    if (!refresh) {
      final cached = await store.getConversations();
      if (cached.isNotEmpty) {
        return cached.map((e) => Conversation.fromJson(e)).toList();
      }
    }
    final res = await api.loadConversations();
    final list = (res.data as List)
        .cast<Map<String, dynamic>>()
        .map(Conversation.fromJson)
        .toList();
    await store.cacheConversations(list.map((e) => e.toJson()).toList());
    return list;
  }

  // --- Messages ---
  Future<List<Message>> getMessages(
    String cid, {
    String? beforeId,
    int limit = 30,
    bool refresh = false,
  }) async {
    if (!refresh && beforeId == null) {
      final cached = await store.getMessages(cid, limit: limit);
      if (cached.isNotEmpty) return cached.map(Message.fromJson).toList();
    }
    final res = await api.loadMessages(cid, beforeId: beforeId, limit: limit);
    final list = (res.data as List)
        .cast<Map<String, dynamic>>()
        .map(Message.fromJson)
        .toList();
    await store.cacheMessages(cid, list.map((e) => e.toJson()).toList());
    return list;
  }

  Future<Message> sendMessage(String cid, Message draft) async {
    // Optimistic update is handled at Cubit level.
    // API will return server message with final id/status.
    final payload = {
      "clientId": draft.clientId,
      "text": draft.text,
      "createdAt": draft.createdAt.toIso8601String(),
    };
    final res = await api.sendMessage(cid, payload);
    final msg = Message.fromJson(Map<String, dynamic>.from(res.data));
    await store.cacheMessages(cid, [msg.toJson()]);
    return msg;
  }

  // --- WebSocket events ---
  final _incomingByConversation = <String, StreamController<Message>>{};

  Stream<Message> incomingMessages(String cid) {
    return _incomingByConversation
        .putIfAbsent(cid, () => StreamController<Message>.broadcast())
        .stream;
  }

  void _onWsEvent(Map<String, dynamic> event) {
    switch (event['type']) {
      case 'message.new':
        final msg = Message.fromJson(Map<String, dynamic>.from(event['data']));
        store.cacheMessages(msg.conversationId, [msg.toJson()]);
        _incomingByConversation[msg.conversationId]?.add(msg);
        break;
      case 'message.ack':
        final cid = event['conversationId'] as String;
        final serverId = event['id'] as String;
        final clientId = event['clientId'] as String?;
        if (clientId != null) {
          // In a full app, reconcile optimistic message with server id.
          _incomingByConversation[cid]?.add(
            Message(
              id: serverId,
              conversationId: cid,
              senderId: event['senderId'] as String? ?? '',
              text: event['text'] as String? ?? '',
              createdAt: DateTime.parse(
                event['createdAt'] as String? ??
                    DateTime.now().toIso8601String(),
              ),
              status: MessageStatus.sent,
              clientId: clientId,
            ),
          );
        }
        break;
      case 'typing.start':
      case 'typing.stop':
      case 'presence.update':
        // Higher-level cubits can listen on ws.status/stream or we can add dedicated streams here.
        break;
    }
  }

  void sendTyping(String cid, bool isTyping) {
    ws.send({
      "type": isTyping ? "typing.start" : "typing.stop",
      "conversationId": cid,
    });
  }

  void dispose() {
    _wsSub?.cancel();
  }
}
