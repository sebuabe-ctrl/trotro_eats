import 'app_user.dart';

abstract class AuthRepository {
  Stream<AppUser?> userChanges();
  Future<void> signUp(String email, String password);
  Future<void> signIn(String email, String password);
  Future<void> sendEmailVerification();
  Future<void> reloadUser();
  Future<String> sendPhoneCode(String phone);
  Future<void> confirmPhoneCode(String verificationId, String code);
  Future<void> signOut();
}
