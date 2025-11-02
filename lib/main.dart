import 'package:chat_app/features/logic/cubits/chat_cubit.dart';
import 'package:chat_app/features/logic/cubits/presence_cubit.dart';
import 'package:chat_app/features/logic/cubits/smart_reply_cubit.dart';
import 'package:chat_app/features/ui/screens/conversations_screen.dart';
import 'package:chat_app/theme/apptheme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/di/injector.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const ChatApp());
}

class ChatApp extends StatelessWidget {
  const ChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<ConversationsCubit>()..load()),
        BlocProvider(create: (_) => getIt<PresenceCubit>()..start()),
        BlocProvider(create: (_) => getIt<SmartReplyCubit>()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Chat',
        theme: buildAppTheme(),
        home: const ConversationsScreen(),
      ),
    );
  }
}
