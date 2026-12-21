import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/result.dart';

class PaymentStart {
  const PaymentStart(this.authorizationUrl, this.callbackUrl);
  final String authorizationUrl;
  final String callbackUrl;
}

class PaymentRepository {
  PaymentRepository(this._functions);

  final FirebaseFunctions _functions;

  Future<Map<String, dynamic>> _call(String name, String orderId) async {
    try {
      final r = await _functions.httpsCallable(name).call({
        'orderId': orderId,
      });
      return Map<String, dynamic>.from(r.data as Map);
    } on FirebaseFunctionsException catch (e) {
      throw AppException(e.message ?? 'Payment service error.');
    }
  }

  Future<PaymentStart> start(String orderId) async {
    final d = await _call('startPayment', orderId);
    return PaymentStart(
      d['authorizationUrl'] as String,
      d['callbackUrl'] as String,
    );
  }

  Future<bool> verify(String orderId) async {
    final d = await _call('verifyPayment', orderId);
    return d['status'] == 'paid';
  }

  Future<void> refund(String orderId) => _call('refundOrder', orderId);
}

final paymentRepositoryProvider = Provider<PaymentRepository>(
  (ref) => PaymentRepository(FirebaseFunctions.instance),
);
