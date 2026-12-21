import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  // userChanges also fires after reload(), so a verified email is seen.
  // Each user is turned into an AppUser with the role from the token.
  @override
  Stream<AppUser?> userChanges() {
    return _auth.userChanges().asyncMap((user) async {
      if (user == null) return null;
      final token = await user.getIdTokenResult(true);
      final claims = token.claims ?? {};
      return AppUser(
        uid: user.uid,
        email: user.email,
        phone: user.phoneNumber,
        emailVerified: user.emailVerified,
        role: (claims['role'] as String?) ?? 'customer',
        vendorId: claims['vendorId'] as String?,
      );
    });
  }

  @override
  Future<void> signUp(String email, String password) async {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await sendEmailVerification();
  }

  @override
  Future<void> signIn(String email, String password) {
    return _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  @override
  Future<void> sendEmailVerification() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  @override
  Future<void> reloadUser() async => _auth.currentUser?.reload();

  // verifyPhoneNumber uses callbacks. A Completer turns the
  // "code sent" callback into a Future that returns the verification ID.
  @override
  Future<String> sendPhoneCode(String phone) {
    final completer = Completer<String>();
    _auth.verifyPhoneNumber(
      phoneNumber: phone,
      codeSent: (verificationId, resendToken) {
        if (!completer.isCompleted) completer.complete(verificationId);
      },
      verificationFailed: (e) {
        if (!completer.isCompleted) completer.completeError(e);
      },
      verificationCompleted: (credential) async {
        await _auth.signInWithCredential(credential);
      },
      codeAutoRetrievalTimeout: (_) {},
    );
    return completer.future;
  }

  @override
  Future<void> confirmPhoneCode(String verificationId, String code) {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: code,
    );
    return _auth.signInWithCredential(credential);
  }

  @override
  Future<void> signOut() => _auth.signOut();
}
