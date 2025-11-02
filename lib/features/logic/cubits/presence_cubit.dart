import 'dart:async';
import 'package:chat_app/features/data/repositories/chat_reposotory.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/network/ws_client.dart';

class PresenceState extends Equatable {
  final WsStatus status;
  const PresenceState(this.status);
  @override
  List<Object?> get props => [status];
}

class PresenceCubit extends Cubit<PresenceState> {
  final ChatRepository repo;
  StreamSubscription? _sub;
  PresenceCubit(this.repo) : super(const PresenceState(WsStatus.disconnected));

  void start() {
    _sub?.cancel();
    _sub = repo.ws.status.listen((s) => emit(PresenceState(s)));
  }

  @override
  Future<void> close() {
    _sub?.cancel();
    return super.close();
  }
}
