/// 빌드 시 --dart-define(-from-file) 로 주입되는 설정
abstract final class AppConfig {
  static const apiBaseUrl = String.fromEnvironment(
    'API_SERVER_URL',
    defaultValue: 'http://localhost:3000',
  );

  /// true 면 로그인 시트에 '개발용 로그인'이 노출된다 (서버 ENABLE_DEV_LOGIN 필요)
  static const devLogin = bool.fromEnvironment('DEV_LOGIN');

  /// Google 로그인 (google_sign_in 7) — 서버가 검증하는 Web Client ID
  static const googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );

  /// iOS Client ID (Info.plist 의 GIDClientID 를 쓰지 않을 때)
  static const googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );
}
