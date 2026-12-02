import 'package:dio/dio.dart';

import '../../core/api_client.dart';
import '../../core/token_storage.dart';

abstract class IAuthRepository {
  Future<Tokens> socialLogin(String token, String provider);
  Future<Tokens> devLogin(String email);
  Future<void> logout(String refreshToken);
}

class AuthRepository implements IAuthRepository {
  AuthRepository(this._dio);
  final Dio _dio;

  @override
  Future<Tokens> socialLogin(String token, String provider) async {
    try {
      final res = await _dio.post(
        '/auth/social-login',
        data: {'token': token, 'provider': provider},
      );
      return tokensFromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  @override
  Future<Tokens> devLogin(String email) async {
    try {
      final res = await _dio.post('/auth/dev-login', data: {'email': email});
      return tokensFromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  @override
  Future<void> logout(String refreshToken) async {
    try {
      await _dio.post('/auth/logout', data: {'refreshToken': refreshToken});
    } catch (_) {
      // 서버 로그아웃 실패해도 로컬 세션은 정리한다
    }
  }
}
