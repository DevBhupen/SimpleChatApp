import 'dart:async';

import 'package:chat_app/features/data/models/converstation.dart';
import 'package:chat_app/features/data/models/message.dart';
import 'package:chat_app/features/data/repositories/chat_reposotory.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

class ConversationsState extends Equatable {
  final bool loading;
  final List<Conversation> items;
  final String? error;

  const ConversationsState({
    this.loading = false,
    this.items = const [],
    this.error,
  });

  ConversationsState copyWith({
    bool? loading,
    List<Conversation>? items,
    String? error,
  }) {
    return ConversationsState(
      loading: loading ?? this.loading,
      items: items ?? this.items,
      error: error,
    );
  }

  @override
  List<Object?> get props => [loading, items, error];
}

class ConversationsCubit extends Cubit<ConversationsState> {
  final ChatRepository repo;
  ConversationsCubit(this.repo) : super(const ConversationsState());

  Future<void> load({bool refresh = false}) async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final list = await repo.getConversations(refresh: refresh);
      emit(state.copyWith(loading: false, items: list));
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }
}

class ChatState extends Equatable {
  final bool loading;
  final bool loadingMore;
  final List<Message> messages; // reverse chronological (newest first)
  final String? error;
  final bool canLoadMore;

  const ChatState({
    this.loading = false,
    this.loadingMore = false,
    this.messages = const [],
    this.error,
    this.canLoadMore = true,
  });

  ChatState copyWith({
    bool? loading,
    bool? loadingMore,
    List<Message>? messages,
    String? error,
    bool? canLoadMore,
  }) {
    return ChatState(
      loading: loading ?? this.loading,
      loadingMore: loadingMore ?? this.loadingMore,
      messages: messages ?? this.messages,
      error: error,
      canLoadMore: canLoadMore ?? this.canLoadMore,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    loadingMore,
    messages,
    error,
    canLoadMore,
  ];
}

class ChatCubit extends Cubit<ChatState> {
  final ChatRepository repo;
  final String conversationId;
  StreamSubscription? _sub;

  ChatCubit({required this.repo, required this.conversationId})
    : super(const ChatState());

  Future<void> init() async {
    await loadInitial();
    _sub?.cancel();
    _sub = repo.incomingMessages(conversationId).listen(_onIncoming);
  }

  Future<void> loadInitial() async {
    emit(state.copyWith(loading: true, error: null));
    try {
      final list = await repo.getMessages(conversationId);
      emit(
        state.copyWith(
          loading: false,
          messages: list,
          canLoadMore: list.length >= 30,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> loadMore() async {
    if (state.loadingMore || !state.canLoadMore || state.messages.isEmpty)
      return;
    emit(state.copyWith(loadingMore: true));
    try {
      final beforeId = state.messages.last.id;
      final more = await repo.getMessages(conversationId, beforeId: beforeId);
      emit(
        state.copyWith(
          loadingMore: false,
          messages: [...state.messages, ...more],
          canLoadMore: more.length >= 30,
        ),
      );
    } catch (e) {
      emit(state.copyWith(loadingMore: false, error: e.toString()));
    }
  }

  Future<void> sendText(String text, String myUserId) async {
    final clientId = const Uuid().v4();
    final optimistic = Message(
      id: "local-$clientId",
      clientId: clientId,
      conversationId: conversationId,
      senderId: myUserId,
      text: text.trim(),
      createdAt: DateTime.now().toUtc(),
      status: MessageStatus.sending,
    );

    emit(state.copyWith(messages: [optimistic, ...state.messages]));
    try {
      final serverMsg = await repo.sendMessage(conversationId, optimistic);
      // Replace optimistic with server message by clientId
      final updated = state.messages
          .map((m) => m.clientId == clientId ? serverMsg : m)
          .toList();
      emit(state.copyWith(messages: updated));
    } catch (e) {
      final failed = state.messages
          .map(
            (m) => m.clientId == clientId
                ? m.copyWith(status: MessageStatus.failed)
                : m,
          )
          .toList();
      emit(state.copyWith(messages: failed, error: e.toString()));
    }
  }

  void resendFailed(Message m, String myUserId) {
    if (m.status == MessageStatus.failed) {
      sendText(m.text, myUserId);
    }
  }

  void setTyping(bool typing) {
    repo.sendTyping(conversationId, typing);
  }

  void _onIncoming(Message m) {
    // Prepend new incoming messages
    emit(state.copyWith(messages: [m, ...state.messages]));
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
