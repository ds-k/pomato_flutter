import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

import '../../../../core/config.dart';
import '../../../../design/design.dart';
import '../../../viewmodels/session_viewmodel.dart';
import '../../layout/layout_page.dart';
import 'privacy_policy_page.dart';

/// 로그인 시트. 로그인 화면에서 열면 성공 시 메인으로, 다른 화면에서 열면 시트만 닫힌다.
Future<void> showLoginBottomSheet(BuildContext context) {
  final fromLoginPage = ModalRoute.of(context)?.isFirst ?? false;
  return showPBottomSheet(
    context,
    builder: (_) => LoginBottomSheet(goHomeOnSuccess: fromLoginPage),
  );
}

class LoginBottomSheet extends ConsumerStatefulWidget {
  const LoginBottomSheet({super.key, this.goHomeOnSuccess = false});

  final bool goHomeOnSuccess;

  @override
  ConsumerState<LoginBottomSheet> createState() => _LoginBottomSheetState();
}

class _LoginBottomSheetState extends ConsumerState<LoginBottomSheet> {
  String? _loading;
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _run(String key, Future<void> Function() action) async {
    setState(() => _loading = key);
    try {
      await action();
      if (!mounted) return;
      final nav = Navigator.of(context);
      nav.pop();
      if (widget.goHomeOnSuccess) {
        nav.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LayoutPage()),
          (_) => false,
        );
      }
    } catch (e) {
      if (mounted) showPToast(context, _message(e));
    } finally {
      if (mounted) setState(() => _loading = null);
    }
  }

  String _message(Object e) {
    final s = e.toString();
    if (s.contains('취소')) return '로그인이 취소되었어요';
    if (s.contains('network') || s.contains('네트워크')) return '네트워크 연결을 확인해주세요';
    return '로그인에 실패했어요. 다시 시도해주세요';
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.read(sessionProvider.notifier);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('로그인하고\n포마토를 시작해보세요', style: PTypo.title3),
            const SizedBox(height: 6),
            Text('소셜 계정으로 3초 만에 가입할 수 있어요', style: PTypo.body2.copyWith(color: PColors.fgNeutralMuted)),
            const SizedBox(height: 28),
            _SocialButton(
              label: 'Google로 계속하기',
              icon: SvgPicture.asset('assets/images/login/google_logo.svg', height: 20),
              bg: Colors.white,
              fg: PColors.fgNeutral,
              border: PColors.googleStroke,
              loading: _loading == 'google',
              onTap: _loading == null ? () => _run('google', vm.signInWithGoogle) : null,
            ),
            const SizedBox(height: 10),
            _SocialButton(
              label: 'Apple로 계속하기',
              icon: SvgPicture.asset('assets/images/login/apple_logo.svg', height: 20),
              bg: PColors.apple,
              fg: Colors.white,
              loading: _loading == 'apple',
              onTap: _loading == null ? () => _run('apple', vm.signInWithApple) : null,
            ),
            if (AppConfig.devLogin) ...[
              const SizedBox(height: 24),
              Row(children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text('개발용 로그인', style: PTypo.caption2),
                ),
                const Expanded(child: Divider()),
              ]),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (label, email) in const [
                    ('의뢰인', 'client@pomato.dev'),
                    ('디자이너', 'designer@pomato.dev'),
                    ('개발자', 'dev@pomato.dev'),
                  ])
                    PChip(
                      label: label,
                      onTap: _loading == null ? () => _run(email, () => vm.devLogin(email)) : null,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(child: PTextField(controller: _emailController, hint: 'email@example.com')),
                  const SizedBox(width: 8),
                  PButton(
                    label: '로그인',
                    size: PButtonSize.medium,
                    expand: false,
                    variant: PButtonVariant.secondary,
                    loading: _loading == 'dev',
                    onPressed: _loading == null
                        ? () {
                            final email = _emailController.text.trim();
                            if (email.isEmpty) return;
                            _run('dev', () => vm.devLogin(email));
                          }
                        : null,
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            Center(
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()),
                ),
                child: Text.rich(
                  TextSpan(
                    style: PTypo.caption2,
                    children: [
                      const TextSpan(text: '계속 진행하면 '),
                      TextSpan(
                        text: '이용약관 및 개인정보 처리방침',
                        style: PTypo.caption2.copyWith(
                          color: PColors.fgNeutralSubtle,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      const TextSpan(text: '에 동의하게 됩니다.'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.bg,
    required this.fg,
    required this.onTap,
    this.border,
    this.loading = false,
  });

  final String label;
  final Widget icon;
  final Color bg;
  final Color fg;
  final Color? border;
  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PRadius.r8),
        side: border == null ? BorderSide.none : BorderSide(color: border!),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(PRadius.r8),
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: loading
              ? Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    icon,
                    const SizedBox(width: 8),
                    Text(label, style: PTypo.label1.copyWith(color: fg)),
                  ],
                ),
        ),
      ),
    );
  }
}
