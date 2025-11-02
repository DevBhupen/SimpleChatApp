class Message {
  final String id;
  final String conversationId;
  final String senderId;
  final String text;
  final DateTime createdAt;
  final MessageStatus status; // sending/sent/failed/read
  final String? clientId; // for matching acks

  Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.createdAt,
    required this.status,
    this.clientId,
  });

  Message copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? text,
    DateTime? createdAt,
    MessageStatus? status,
    String? clientId,
  }) {
    return Message(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
      status: status ?? this.status,
      clientId: clientId ?? this.clientId,
    );
  }

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    id: json['id'] as String,
    conversationId: json['conversationId'] as String,
    senderId: json['senderId'] as String,
    text: json['text'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
    status: _statusFrom(json['status'] as String?),
    clientId: json['clientId'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'conversationId': conversationId,
    'senderId': senderId,
    'text': text,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
    'clientId': clientId,
  };

  static MessageStatus _statusFrom(String? s) {
    switch (s) {
      case 'sent':
        return MessageStatus.sent;
      case 'failed':
        return MessageStatus.failed;
      case 'read':
        return MessageStatus.read;
      default:
        return MessageStatus.sending;
    }
  }
}

enum MessageStatus { sending, sent, failed, read }
