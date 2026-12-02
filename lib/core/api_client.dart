import 'dart:async';

import 'package:dio/dio.dart';

import 'config.dart';
import 'token_storage.dart';

/// 서버 에러를 사용자에게 보여줄 수 있는 메시지로 변환
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  factory ApiException.from(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final data = error.response?.data;
      String? msg;
      if (data is Map && data['message'] != null) {
        final m = data['message'];
        msg = m is List ? m.join('\n') : m.toString();
      }
      if (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout) {
        msg = '네트워크 연결을 확인해주세요';
      }
      return ApiException(
        msg ?? '잠시 후 다시 시도해주세요',
        statusCode: error.response?.statusCode,
      );
    }
    return ApiException('알 수 없는 오류가 발생했어요');
  }

  @override
  String toString() => message;
}

Tokens tokensFromJson(Map<String, dynamic> json) => Tokens(
  accessToken: json['access_token'] as String,
  refreshToken: json['refresh_token'] as String,
);

/// Access token 자동 첨부 + 401 시 refresh 후 1회 재시도 (동시 요청은 refresh 1번만)
Dio createApiDio({
  required TokenStorage storage,
  required void Function() onSessionExpired,
}) {
  final options = BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: const Duration(seconds: 8),
    receiveTimeout: const Duration(seconds: 15),
    contentType: Headers.jsonContentType,
  );
  final dio = Dio(options);
  final refreshDio = Dio(options);
  Completer<bool>? refreshing;

  Future<bool> refresh() async {
    if (refreshing != null) return refreshing!.future;
    final completer = refreshing = Completer<bool>();
    try {
      final current = storage.current;
      if (current == null) {
        completer.complete(false);
      } else {
        final res = await refreshDio.post(
          '/auth/refresh',
          data: {'refreshToken': current.refreshToken},
        );
        await storage.save(tokensFromJson(res.data as Map<String, dynamic>));
        completer.complete(true);
      }
    } catch (_) {
      completer.complete(false);
    } finally {
      refreshing = null;
    }
    return completer.future;
  }

  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        final token = storage.current?.accessToken;
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final req = error.requestOptions;
        final is401 = error.response?.statusCode == 401;
        if (!is401 || req.extra['retried'] == true || storage.current == null) {
          return handler.next(error);
        }
        final ok = await refresh();
        if (!ok) {
          await storage.clear();
          onSessionExpired();
          return handler.next(error);
        }
        req.extra['retried'] = true;
        req.headers['Authorization'] = 'Bearer ${storage.current!.accessToken}';
        try {
          final response = await dio.fetch(req);
          handler.resolve(response);
        } on DioException catch (e) {
          handler.next(e);
        }
      },
    ),
  );
  return dio;
}
