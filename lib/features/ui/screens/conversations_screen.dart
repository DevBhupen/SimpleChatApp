import 'package:chat_app/features/logic/cubits/chat_cubit.dart';
import 'package:chat_app/features/ui/screens/chat_screen.dart';
import 'package:chat_app/features/ui/widgets/conversation_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ConversationsScreen extends StatelessWidget {
  const ConversationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chats')),
      body: RefreshIndicator(
        onRefresh: () => context.read<ConversationsCubit>().load(refresh: true),
        child: BlocBuilder<ConversationsCubit, ConversationsState>(
          builder: (context, state) {
            if (state.loading && state.items.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.error != null && state.items.isEmpty) {
              return Center(child: Text('Error: ${state.error}'));
            }
            return ListView.separated(
              itemCount: state.items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final c = state.items[index];
                return ConversationTile(
                  conversation: c,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ChatScreen(conversationId: c.id, title: c.title),
                      ),
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
