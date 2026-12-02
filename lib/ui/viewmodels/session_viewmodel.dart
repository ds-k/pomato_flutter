import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../core/config.dart';
import '../../core/token_storage.dart';
import '../../data/models/user.dart';
import '../../design/design.dart';
import '../pages/login/login_page.dart';
import '../providers/providers.dart';

enum SessionStatus { unknown, guest, authenticated }

class SessionState {
  const SessionState(this.status, [this.me]);
  final SessionStatus status;
  final Me? me;

  bool get isLoggedIn => status == SessionStatus.authenticated && me != null;
}

class SessionViewModel extends Notifier<SessionState> {
  static Future<void>? _googleInit;

  @override
  SessionState build() => const SessionState(SessionStatus.unknown);

  TokenStorage get _storage => ref.read(tokenStorageProvider);

  /// google_sign_in 7: 앱 생명주기 동안 initialize 는 한 번만
  Future<void> _ensureGoogle() =>
      _googleInit ??= GoogleSignIn.instance.initialize(
        clientId: AppConfig.googleIosClientId.isEmpty
            ? null
            : AppConfig.googleIosClientId,
        serverClientId: AppConfig.googleServerClientId.isEmpty
            ? null
            : AppConfig.googleServerClientId,
      );

  /// 앱 시작 시 저장된 토큰으로 세션 복원
  Future<void> restore() async {
    final tokens = await _storage.load();
    if (tokens == null) {
      state = const SessionState(SessionStatus.guest);
      return;
    }
    try {
      final me = await ref.read(userRepositoryProvider).getMe();
      state = SessionState(SessionStatus.authenticated, me);
    } catch (_) {
      await _storage.clear();
      state = const SessionState(SessionStatus.guest);
    }
  }

  Future<void> _completeLogin(Tokens tokens) async {
    await _storage.save(tokens);
    final me = await ref.read(userRepositoryProvider).getMe();
    state = SessionState(SessionStatus.authenticated, me);
  }

  Future<void> signInWithGoogle() async {
    await _ensureGoogle();
    final google = GoogleSignIn.instance;
    if (!google.supportsAuthenticate()) {
      throw Exception('이 플랫폼에서는 Google 로그인을 지원하지 않아요');
    }
    final GoogleSignInAccount account;
    try {
      account = await google.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw Exception('로그인이 취소되었어요');
      }
      rethrow;
    }
    final idToken = account.authentication.idToken;
    if (idToken == null) throw Exception('Google 인증 정보를 가져오지 못했어요');
    final tokens = await ref
        .read(authRepositoryProvider)
        .socialLogin(idToken, 'google');
    await _completeLogin(tokens);
  }

  Future<void> signInWithApple() async {
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );
    final token = credential.identityToken;
    if (token == null) throw Exception('Apple 인증 정보를 가져오지 못했어요');
    final tokens = await ref
        .read(authRepositoryProvider)
        .socialLogin(token, 'apple');
    await _completeLogin(tokens);
  }

  Future<void> devLogin(String email) async {
    final tokens = await ref.read(authRepositoryProvider).devLogin(email);
    await _completeLogin(tokens);
  }

  Future<void> refreshMe() async {
    if (!state.isLoggedIn) return;
    try {
      final me = await ref.read(userRepositoryProvider).getMe();
      state = SessionState(SessionStatus.authenticated, me);
    } catch (_) {}
  }

  Future<void> updateMe({
    String? nickname,
    String? bio,
    String? role,
    List<String>? skills,
  }) async {
    final me = await ref
        .read(userRepositoryProvider)
        .updateMe(nickname: nickname, bio: bio, role: role, skills: skills);
    state = SessionState(SessionStatus.authenticated, me);
  }

  Future<void> logout() async {
    final refresh = _storage.current?.refreshToken;
    if (refresh != null) await ref.read(authRepositoryProvider).logout(refresh);
    if (_googleInit != null) {
      unawaited(GoogleSignIn.instance.signOut().catchError((_) {}));
    }
    await _storage.clear();
    state = const SessionState(SessionStatus.guest);
    _goToLogin();
  }

  /// refresh 실패 등으로 세션이 만료됐을 때 (api_client 에서 호출)
  void onExpired() {
    if (state.status != SessionStatus.authenticated) return;
    state = const SessionState(SessionStatus.guest);
    _goToLogin(message: '로그인이 만료되었어요. 다시 로그인해주세요');
  }

  void _goToLogin({String? message}) {
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
    if (message != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = navigatorKey.currentContext;
        if (ctx != null) showPToast(ctx, message, icon: Icons.info_rounded);
      });
    }
  }
}

final sessionProvider = NotifierProvider<SessionViewModel, SessionState>(
  SessionViewModel.new,
);

/// 로그인한 내 id (비로그인 null)
final myIdProvider = Provider<String?>(
  (ref) => ref.watch(sessionProvider).me?.id,
);
