class User {
  final int? id;
  final String name;
  final String email;
  final String passwordHash;

  User({
    this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
  });

  Map<String, dynamic> toMap() => {
    if (id != null) 'id': id,
    'name': name,
    'email': email,
    'password': passwordHash,
  };

  factory User.fromMap(Map<String, dynamic> m) => User(
    id: m['id'] as int?,
    name: m['name'],
    email: m['email'],
    passwordHash: m['password'],
  );

  User copyWith({int? id, String? name, String? email, String? passwordHash}) =>
      User(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        passwordHash: passwordHash ?? this.passwordHash,
      );
}
