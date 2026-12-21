import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';

class SmsException implements Exception {
  const SmsException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Turns 024 123 4567 or +233 24 123 4567 into 233241234567.
String toInternational(String phone) {
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('233')) return digits;
  if (digits.startsWith('0')) return '233${digits.substring(1)}';
  return digits;
}

class SmsApi {
  SmsApi(this._dio);

  final Dio _dio;

  Future<String> send(String phone, String message) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v2/sms/send',
        data: {
          'sender': 'TroTroEats',
          'message': message,
          'recipients': [toInternational(phone)],
        },
      );
      final data = response.data!['data'] as List<dynamic>;
      return (data.first as Map<String, dynamic>)['id'] as String;
    } on DioException catch (e) {
      throw SmsException(_explain(e));
    }
  }

  String _explain(DioException e) {
    final status = e.response?.statusCode;
    final body = e.response?.data;
    final serverMessage = body is Map ? body['message'] as String? : null;
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout =>
        'The SMS server is too slow. Try again shortly.',
      DioExceptionType.connectionError =>
        'Cannot reach the SMS server. Check your connection.',
      _ when status == 401 => 'The SMS key was rejected.',
      _ when status == 400 => serverMessage ?? 'The SMS was not valid.',
      _ when status != null && status >= 500 =>
        'The SMS service is unavailable after 3 retries.',
      _ => 'The SMS could not be sent.',
    };
  }
}

const _smsKey = String.fromEnvironment('ARKESEL_KEY');
const _smsBase = String.fromEnvironment(
  'SMS_BASE',
  defaultValue: 'http://10.0.2.2:3002',
);

final smsApiProvider = Provider<SmsApi>(
  (ref) => SmsApi(buildDio(baseUrl: _smsBase, apiKey: _smsKey)),
);
