import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Tokens {
  const Tokens({required this.accessToken, required this.refreshToken});
  final String accessToken;
  final String refreshToken;
}

/// 토큰을 메모리 + 보안 저장소에 보관
class TokenStorage {
  TokenStorage([FlutterSecureStorage? storage])
      : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const _kAccess = 'access_token';
  static const _kRefresh = 'refresh_token';

  Tokens? _cache;
  Tokens? get current => _cache;

  Future<Tokens?> load() async {
    try {
      final access = await _storage.read(key: _kAccess);
      final refresh = await _storage.read(key: _kRefresh);
      if (access == null || refresh == null) return null;
      return _cache = Tokens(accessToken: access, refreshToken: refresh);
    } catch (_) {
      return null;
    }
  }

  Future<void> save(Tokens tokens) async {
    _cache = tokens;
    try {
      await _storage.write(key: _kAccess, value: tokens.accessToken);
      await _storage.write(key: _kRefresh, value: tokens.refreshToken);
    } catch (_) {
      // 저장 실패 시에도 메모리 세션은 유지
    }
  }

  Future<void> clear() async {
    _cache = null;
    try {
      await _storage.delete(key: _kAccess);
      await _storage.delete(key: _kRefresh);
    } catch (_) {}
  }
}
