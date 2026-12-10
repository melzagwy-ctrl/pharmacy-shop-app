enum AppRole { owner, user, unknown }

class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.role,
  });

  final String uid;
  final String email;
  final String name;
  final AppRole role;

  bool get isOwner => role == AppRole.owner;
}
