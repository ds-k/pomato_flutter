/// 빌드 시 --dart-define(-from-file) 로 주입되는 설정
abstract class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_SERVER_URL',
    defaultValue: 'http://localhost:3000',
  );

  /// true 면 로그인 화면에 '개발용 이메일 로그인'이 노출된다 (서버 ENABLE_DEV_LOGIN 필요)
  static const devLogin = bool.fromEnvironment('DEV_LOGIN', defaultValue: false);
}
