import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

class BiometricGate {
  final _auth = LocalAuthentication();

  Future<bool> confirm(String reason) async {
    final supported = await _auth.isDeviceSupported();
    final enrolled = (await _auth.getAvailableBiometrics()).isNotEmpty;
    if (!supported || !enrolled) return true;
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
      );
    } on LocalAuthException {
      // local_auth 3 reports Cancel, lockout and similar errors this way.
      return false;
    } on PlatformException {
      return false;
    }
  }
}
