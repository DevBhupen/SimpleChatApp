import 'package:flutter/material.dart';

import '../../data/models/message.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final bool isMine;
  final VoidCallback? onRetry;
  final VoidCallback? onLongPress;

  const MessageBubble({
    super.key,
    required this.message,
    required this.isMine,
    this.onRetry,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bg = isMine
        ? theme.colorScheme.primary
        : theme.colorScheme.surfaceContainerHighest;
    final fg = isMine
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurfaceVariant;
    final align = isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start;

    Widget bubble = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: align,
            children: [
              Text(message.text, style: TextStyle(color: fg)),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatTime(message.createdAt),
                    style: TextStyle(color: fg.withOpacity(0.8), fontSize: 11),
                  ),
                  const SizedBox(width: 6),
                  if (isMine)
                    _StatusIcon(
                      status: message.status,
                      onRetry: onRetry,
                      color: fg,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        mainAxisAlignment: isMine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [bubble],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final ap = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $ap';
  }
}

class _StatusIcon extends StatelessWidget {
  final MessageStatus status;
  final Color color;
  final VoidCallback? onRetry;

  const _StatusIcon({required this.status, required this.color, this.onRetry});

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case MessageStatus.sending:
        return Icon(Icons.access_time, size: 14, color: color.withOpacity(0.8));
      case MessageStatus.sent:
        return Icon(Icons.check, size: 14, color: color.withOpacity(0.9));
      case MessageStatus.read:
        return Icon(Icons.done_all, size: 16, color: color);
      case MessageStatus.failed:
        return GestureDetector(
          onTap: onRetry,
          child: Icon(Icons.error, size: 16, color: Colors.redAccent),
        );
    }
  }
}
