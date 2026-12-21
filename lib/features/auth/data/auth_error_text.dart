import 'package:firebase_auth/firebase_auth.dart';

String authErrorText(Object error) {
  if (error is! FirebaseAuthException) return 'Something went wrong.';
  return switch (error.code) {
    'channel-error' => 'Enter your email and password.',
    'invalid-email' => 'That email address is not valid.',
    'weak-password' => 'Use at least 6 characters for the password.',
    'email-already-in-use' => 'An account already uses this email.',
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' =>
      'Email or password is wrong.',
    'invalid-phone-number' => 'Enter the number like +233241234567.',
    'invalid-verification-code' => 'That code is not correct.',
    'too-many-requests' => 'Too many tries. Wait a moment and retry.',
    _ => error.message ?? 'Sign-in failed.',
  };
}
