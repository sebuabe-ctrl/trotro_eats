import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'interceptors.dart';

Dio buildDio({required String baseUrl, String? apiKey}) {
  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 10),
      contentType: Headers.jsonContentType,
    ),
  );
  if (apiKey != null) dio.interceptors.add(ApiKeyInterceptor(apiKey));
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (line) => debugPrint('$line'),
      ),
    );
  }
  dio.interceptors.add(RetryInterceptor(dio));
  return dio;
}
