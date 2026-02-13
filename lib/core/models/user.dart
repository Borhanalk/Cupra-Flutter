class User {
  final String id;
  final String email;
  final String password; // In production, this should be hashed
  final String fullName;
  final String role; // 'user' or 'admin'
  final DateTime createdAt;

  User({
    required this.id,
    required this.email,
    required this.password,
    required this.fullName,
    this.role = 'user',
    required this.createdAt,
  });

  User copyWith({
    String? id,
    String? email,
    String? password,
    String? fullName,
    String? role,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'password': password,
      'fullName': fullName,
      'role': role,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      fullName: json['fullName'] as String,
      role: json['role'] as String? ?? 'user',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
