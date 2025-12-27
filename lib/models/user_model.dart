class User {
  final String id;
  final String name;
  final DateTime? lastSeen;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final bool isOnline;
  final String avatarColor;

  User({
    required this.id,
    required this.name,
    this.lastSeen,
    this.lastMessage,
    this.lastMessageTime,
    this.isOnline = false,
    this.avatarColor = 'blue',
  });

  String get initial => name.isNotEmpty ? name[0].toUpperCase() : '?';

  User copyWith({
    String? id,
    String? name,
    DateTime? lastSeen,
    String? lastMessage,
    DateTime? lastMessageTime,
    bool? isOnline,
    String? avatarColor,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      lastSeen: lastSeen ?? this.lastSeen,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      isOnline: isOnline ?? this.isOnline,
      avatarColor: avatarColor ?? this.avatarColor,
    );
  }
}