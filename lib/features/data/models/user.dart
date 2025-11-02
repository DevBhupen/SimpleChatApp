class User {
  final String id;
  final String displayName;
  final String? avatarUrl;
  final bool isOnline;

  User({
    required this.id,
    required this.displayName,
    this.avatarUrl,
    this.isOnline = false,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as String,
    displayName: json['displayName'] as String? ?? '',
    avatarUrl: json['avatarUrl'] as String?,
    isOnline: json['isOnline'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'displayName': displayName,
    'avatarUrl': avatarUrl,
    'isOnline': isOnline,
  };
}
