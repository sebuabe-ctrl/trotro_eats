import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiKeyInterceptor extends Interceptor {
  ApiKeyInterceptor(this.apiKey);

  final String apiKey;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['api-key'] = apiKey;
    handler.next(options);
  }
}

class RetryInterceptor extends Interceptor {
  RetryInterceptor(this.dio, {this.maxRetries = 3});

  final Dio dio;
  final int maxRetries;

  bool _shouldRetry(DioException e) {
    final status = e.response?.statusCode ?? 0;
    return e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        status >= 500;
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final attempt = (options.extra['attempt'] as int?) ?? 0;
    if (!_shouldRetry(err) || attempt >= maxRetries) {
      handler.next(err);
      return;
    }
    // Wait 0.5 s, then 1 s, then 2 s before each new attempt.
    final wait = Duration(milliseconds: 500 * (1 << attempt));
    debugPrint('Retry ${attempt + 1} of $maxRetries in $wait');
    await Future<void>.delayed(wait);
    options.extra['attempt'] = attempt + 1;
    try {
      final response = await dio.fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}
