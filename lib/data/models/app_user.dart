class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
  });

  final String uid;
  final String email;
  final String displayName;

  /// First name for greetings, e.g. "Hi, Ayesha".
  String get firstName {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return email.split('@').first;
    return trimmed.split(RegExp(r'\s+')).first;
  }

  factory AppUser.fake() => const AppUser(
    uid: 'fake-user',
    email: 'ayesha@student.pk',
    displayName: 'Ayesha Khan',
  );
}
