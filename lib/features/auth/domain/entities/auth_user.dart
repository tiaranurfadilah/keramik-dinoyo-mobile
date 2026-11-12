class AuthUser {
  final String name;
  final String email;
  final String phone;

  const AuthUser({
    required this.name,
    required this.email,
    required this.phone,
  });

  String get firstName {
    final trimmedName = name.trim();
    return trimmedName.isEmpty
        ? 'Pengunjung'
        : trimmedName.split(RegExp(r'\s+')).first;
  }
}
