class UserSession {
  final String username;
  final String email;
  final DateTime savedAt;

  const UserSession({
    required this.username,
    required this.email,
    required this.savedAt,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) => UserSession(
        username: json['username'] as String? ?? 'Kopi Lover',
        email: json['email'] as String? ?? '',
        savedAt: DateTime.tryParse(json['savedAt'] as String? ?? '') ??
            DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        'username': username,
        'email': email,
        'savedAt': savedAt.toIso8601String(),
      };
}
