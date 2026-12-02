import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/design.dart';
import '../pages/login/widget/login_bottom_sheet.dart';
import '../viewmodels/session_viewmodel.dart';

/// 로그인이 필요한 액션 전에 호출. 비로그인이면 로그인 시트를 띄우고 결과를 반환한다.
Future<bool> ensureLoggedIn(BuildContext context, WidgetRef ref) async {
  if (ref.read(sessionProvider).isLoggedIn) return true;
  await showLoginBottomSheet(context);
  return ref.read(sessionProvider).isLoggedIn;
}

/// 비로그인 상태의 탭 화면
class LoginRequiredView extends ConsumerWidget {
  const LoginRequiredView({super.key, required this.title, required this.description, this.icon = Icons.lock_outline_rounded});

  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PEmptyState(
      icon: icon,
      title: title,
      description: description,
      action: PButton(
        label: '로그인하기',
        size: PButtonSize.medium,
        expand: false,
        onPressed: () => showLoginBottomSheet(context),
      ),
    );
  }
}

/// 공통 에러 뷰
class ErrorRetryView extends StatelessWidget {
  const ErrorRetryView({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return PEmptyState(
      icon: Icons.wifi_off_rounded,
      title: '불러오지 못했어요',
      description: error.toString(),
      action: PButton(
        label: '다시 시도',
        variant: PButtonVariant.secondary,
        size: PButtonSize.medium,
        expand: false,
        onPressed: onRetry,
      ),
    );
  }
}
