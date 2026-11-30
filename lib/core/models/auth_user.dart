class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final int createdAt;

  AuthUser copyWith({String? name, String? email}) => AuthUser(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'createdAt': createdAt,
      };

  static AuthUser? fromJson(dynamic raw) {
    if (raw is! Map) return null;
    final m = Map<String, dynamic>.from(raw);
    final id = m['id'];
    final name = m['name'];
    final email = m['email'];
    final createdAt = m['createdAt'];
    if (id is! String || name is! String || email is! String) return null;
    if (createdAt is! num) return null;
    return AuthUser(id: id, name: name, email: email, createdAt: createdAt.toInt());
  }
}

class StoredUser extends AuthUser {
  const StoredUser({
    required super.id,
    required super.name,
    required super.email,
    required super.createdAt,
    required this.passHash,
  });

  final String passHash;

  AuthUser toAuthUser() => AuthUser(id: id, name: name, email: email, createdAt: createdAt);

  @override
  Map<String, dynamic> toJson() => {
        ...super.toJson(),
        'passHash': passHash,
      };

  static StoredUser? fromJson(dynamic raw) {
    final base = AuthUser.fromJson(raw);
    if (raw is! Map || base == null) return null;
    final passHash = raw['passHash'];
    if (passHash is! String) return null;
    return StoredUser(
      id: base.id,
      name: base.name,
      email: base.email,
      createdAt: base.createdAt,
      passHash: passHash,
    );
  }
}
