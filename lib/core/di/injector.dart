import 'package:chat_app/core/config/app_config.dart';
import 'package:chat_app/core/network/api_client.dart';
import 'package:chat_app/core/network/ws_client.dart';
import 'package:chat_app/core/storage/local_store.dart';
import 'package:chat_app/features/data/remote/chat_api.dart';
import 'package:chat_app/features/data/repositories/chat_reposotory.dart';
import 'package:chat_app/features/logic/cubits/chat_cubit.dart';
import 'package:chat_app/features/logic/cubits/presence_cubit.dart';
import 'package:chat_app/features/logic/cubits/smart_reply_cubit.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_flutter/hive_flutter.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  await Hive.initFlutter();
  await LocalStore.registerAdapters();
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    ),
  );

  getIt.registerLazySingleton(() => ApiClient(dio));
  getIt.registerLazySingleton(() => WsClient(AppConfig.wsUrl));
  getIt.registerLazySingleton(() => LocalStore());
  getIt.registerLazySingleton(() => ChatApi(getIt<ApiClient>()));
  getIt.registerLazySingleton(
    () => ChatRepository(
      api: getIt<ChatApi>(),
      ws: getIt<WsClient>(),
      store: getIt<LocalStore>(),
    ),
  );

  getIt.registerFactory(() => ConversationsCubit(getIt<ChatRepository>()));
  getIt.registerFactoryParam<ChatCubit, String, void>(
    (conversationId, _) => ChatCubit(
      repo: getIt<ChatRepository>(),
      conversationId: conversationId,
    ),
  );
  getIt.registerFactory(() => PresenceCubit(getIt<ChatRepository>()));
  getIt.registerFactory(() => SmartReplyCubit());
}
