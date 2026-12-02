import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api_client.dart';
import '../../core/token_storage.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/chat_repository.dart';
import '../../data/repositories/project_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../viewmodels/session_viewmodel.dart';

/// 세션 만료 시 로그인 화면으로 보내기 위한 전역 네비게이터
final navigatorKey = GlobalKey<NavigatorState>();

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final dioProvider = Provider<Dio>((ref) {
  return createApiDio(
    storage: ref.read(tokenStorageProvider),
    onSessionExpired: () => ref.read(sessionProvider.notifier).onExpired(),
  );
});

final authRepositoryProvider = Provider<IAuthRepository>(
  (ref) => AuthRepository(ref.read(dioProvider)),
);
final userRepositoryProvider = Provider<IUserRepository>(
  (ref) => UserRepository(ref.read(dioProvider)),
);
final projectRepositoryProvider = Provider<IProjectRepository>(
  (ref) => ProjectRepository(ref.read(dioProvider)),
);
final chatRepositoryProvider = Provider<IChatRepository>(
  (ref) => ChatRepository(ref.read(dioProvider)),
);
