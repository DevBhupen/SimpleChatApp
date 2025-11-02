import 'package:chat_app/features/data/models/message.dart';
import 'package:chat_app/features/logic/cubits/chat_cubit.dart';
import 'package:chat_app/features/logic/cubits/smart_reply_cubit.dart';
import 'package:chat_app/features/ui/widgets/message_bubble.dart';
import 'package:chat_app/features/ui/widgets/message_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/di/injector.dart';

class ChatScreen extends StatelessWidget {
  final String conversationId;
  final String title;
  const ChatScreen({
    super.key,
    required this.conversationId,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChatCubit>(param1: conversationId)..init(),
      child: _ChatView(title: title),
    );
  }
}

class _ChatView extends StatefulWidget {
  final String title;
  const _ChatView({required this.title});

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final controller = ScrollController();
  final myUserId = 'me'; // TODO replace with your auth user id

  @override
  void initState() {
    super.initState();
    controller.addListener(_onScroll);
  }

  void _onScroll() {
    final c = context.read<ChatCubit>();
    if (controller.position.pixels >=
        controller.position.maxScrollExtent - 100) {
      c.loadMore();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final smart = context.read<SmartReplyCubit>();
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: Column(
        children: [
          Expanded(
            child: BlocBuilder<ChatCubit, ChatState>(
              builder: (context, state) {
                if (state.loading && state.messages.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                return NotificationListener<UserScrollNotification>(
                  onNotification: (_) => false,
                  child: ListView.builder(
                    reverse: true,
                    controller: controller,
                    itemCount:
                        state.messages.length + (state.loadingMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index == state.messages.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final m = state.messages[index];
                      final isMine = m.senderId == myUserId;
                      return MessageBubble(
                        message: m,
                        isMine: isMine,
                        onRetry: isMine && m.status == MessageStatus.failed
                            ? () => context.read<ChatCubit>().resendFailed(
                                m,
                                myUserId,
                              )
                            : null,
                        onLongPress: () {
                          smart.suggest(m.text);
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
          BlocBuilder<SmartReplyCubit, List<String>>(
            builder: (context, suggestions) {
              if (suggestions.isEmpty) return const SizedBox.shrink();
              return SizedBox(
                height: 46,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  scrollDirection: Axis.horizontal,
                  itemCount: suggestions.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) => ActionChip(
                    label: Text(suggestions[i]),
                    onPressed: () {
                      context.read<ChatCubit>().sendText(
                        suggestions[i],
                        myUserId,
                      );
                      context.read<SmartReplyCubit>().clear();
                    },
                  ),
                ),
              );
            },
          ),
          MessageInput(
            onSend: (text) =>
                context.read<ChatCubit>().sendText(text, myUserId),
            onTyping: (typing) => context.read<ChatCubit>().setTyping(typing),
          ),
        ],
      ),
    );
  }
}
