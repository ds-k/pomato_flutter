import 'package:dio/dio.dart';

import '../../core/api_client.dart';
import '../models/user.dart';

abstract class IUserRepository {
  Future<Me> getMe();
  Future<Me> updateMe({
    String? nickname,
    String? bio,
    String? role,
    List<String>? skills,
  });
  Future<UserProfile> getProfile(String userId);
}

class UserRepository implements IUserRepository {
  UserRepository(this._dio);
  final Dio _dio;

  @override
  Future<Me> getMe() async {
    try {
      final res = await _dio.get('/users/me');
      return Me.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  @override
  Future<Me> updateMe({
    String? nickname,
    String? bio,
    String? role,
    List<String>? skills,
  }) async {
    try {
      final res = await _dio.patch(
        '/users/me',
        data: {
          'nickname': ?nickname,
          'bio': ?bio,
          'role': ?role,
          'skills': ?skills,
        },
      );
      return Me.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  @override
  Future<UserProfile> getProfile(String userId) async {
    try {
      final res = await _dio.get('/users/$userId');
      return UserProfile.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
