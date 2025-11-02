import 'package:flutter/material.dart';

class MessageInput extends StatefulWidget {
  final void Function(String text) onSend;
  final void Function(bool typing)? onTyping;
  const MessageInput({super.key, required this.onSend, this.onTyping});

  @override
  State<MessageInput> createState() => _MessageInputState();
}

class _MessageInputState extends State<MessageInput> {
  final controller = TextEditingController();
  bool _typing = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    final isTyping = v.trim().isNotEmpty;
    if (isTyping != _typing) {
      _typing = isTyping;
      widget.onTyping?.call(_typing);
    }
  }

  void _send() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    controller.clear();
    _onChanged('');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: _onChanged,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                decoration: const InputDecoration(hintText: 'Message'),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(icon: const Icon(Icons.send), onPressed: _send),
          ],
        ),
      ),
    );
  }
}
