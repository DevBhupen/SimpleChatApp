import 'package:flutter_bloc/flutter_bloc.dart';

/// Simple stub for AI-powered smart replies. Replace with your LLM API.
class SmartReplyCubit extends Cubit<List<String>> {
  SmartReplyCubit() : super(const []);

  void suggest(String lastMessage) {
    // Very naive suggestions for demo (replace this with real API call).
    final text = lastMessage.toLowerCase();
    final list = <String>[];
    if (text.contains('hello') || text.contains('hi')) {
      list.addAll(['Hey!', 'Hi there 👋', 'Hello!']);
    } else if (text.contains('thanks')) {
      list.addAll(['Anytime!', 'You’re welcome 🙌', 'No problem']);
    } else {
      list.addAll(['Sounds good', 'Let’s do it', 'Can we talk later?']);
    }
    emit(list);
  }

  void clear() => emit(const []);
}
