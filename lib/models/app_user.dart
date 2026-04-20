class AppUser {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoURL;

  const AppUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoURL,
  });

  factory AppUser.fromFirebaseUser(dynamic user) {
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoURL: user.photoURL,
    );
  }
}