import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
class LoginRequiredView extends StatelessWidget {
  const LoginRequiredView({
    super.key,
    required this.title,
    required this.description,
    this.icon = Icons.lock_rounded,
  });

  final String title;
  final String description;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return PEmptyState(
      icon: icon,
      mood: PomatoMood.wink,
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
