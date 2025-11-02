class Conversation {
  final String id;
  final String title;
  final String lastMessagePreview;
  final DateTime updatedAt;
  final int unreadCount;
  final List<String> memberIds;

  Conversation({
    required this.id,
    required this.title,
    required this.lastMessagePreview,
    required this.updatedAt,
    required this.unreadCount,
    required this.memberIds,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    lastMessagePreview: json['lastMessagePreview'] as String? ?? '',
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    unreadCount: (json['unreadCount'] ?? 0) as int,
    memberIds: (json['memberIds'] as List? ?? const []).cast<String>(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'lastMessagePreview': lastMessagePreview,
    'updatedAt': updatedAt.toIso8601String(),
    'unreadCount': unreadCount,
    'memberIds': memberIds,
  };
}
