class AppUser {
  const AppUser({
    required this.uid,
    this.email,
    this.phone,
    this.emailVerified = false,
    this.role = 'customer',
    this.vendorId,
  });

  final String uid;
  final String? email;
  final String? phone;
  final bool emailVerified;
  final String role;
  final String? vendorId;

  bool get needsEmailVerification =>
      email != null && !emailVerified && phone == null;
}
