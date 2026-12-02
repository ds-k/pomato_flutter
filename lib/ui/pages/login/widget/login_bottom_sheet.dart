import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/config.dart';
import '../../../../design/design.dart';
import '../../../viewmodels/session_viewmodel.dart';
import '../../layout/layout_page.dart';
import 'privacy_policy_page.dart';

/// 로그인 시트. 로그인 화면에서 열면 성공 시 메인으로, 다른 화면에서 열면 시트만 닫힌다.
Future<void> showLoginBottomSheet(BuildContext context) {
  final fromLoginPage = ModalRoute.of(context)?.isFirst ?? false;
  return showPSheet(
    context,
    peek: PomatoMood.wink,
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
      if (mounted) showPToast(context, _message(e), icon: Icons.error_rounded);
    } finally {
      if (mounted) setState(() => _loading = null);
    }
  }

  String _message(Object e) {
    final s = e.toString();
    if (s.contains('취소')) return '로그인이 취소되었어요';
    if (s.contains('지원하지 않')) return s.replaceFirst('Exception: ', '');
    if (s.contains('network') || s.contains('네트워크')) return '네트워크 연결을 확인해주세요';
    return '로그인에 실패했어요. 다시 시도해주세요';
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final vm = ref.read(sessionProvider.notifier);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('로그인하고\n포마토를 시작해보세요', style: PTypo.title2.c(p.fg)),
          const SizedBox(height: 6),
          Text(
            '소셜 계정으로 3초 만에 가입할 수 있어요',
            style: PTypo.subhead.c(p.fgSecondary),
          ),
          const SizedBox(height: 26),
          _SocialButton(
            label: 'Google로 계속하기',
            icon: SvgPicture.asset(
              'assets/images/login/google_logo.svg',
              height: 20,
            ),
            bg: Colors.white,
            fg: const Color(0xFF1F1F1F),
            border: const Color(0xFFDADCE0),
            loading: _loading == 'google',
            onTap: _loading == null
                ? () => _run('google', vm.signInWithGoogle)
                : null,
          ),
          const SizedBox(height: 10),
          _SocialButton(
            label: 'Apple로 계속하기',
            icon: Icon(
              Icons.apple,
              size: 24,
              color: p.isDark ? Colors.black : Colors.white,
            ),
            bg: p.isDark ? Colors.white : Colors.black,
            fg: p.isDark ? Colors.black : Colors.white,
            loading: _loading == 'apple',
            onTap: _loading == null
                ? () => _run('apple', vm.signInWithApple)
                : null,
          ),
          if (AppConfig.devLogin) ...[
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(child: Divider(color: p.separator)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text('개발용 로그인', style: PTypo.caption.c(p.fgTertiary)),
                ),
                Expanded(child: Divider(color: p.separator)),
              ],
            ),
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
                    onTap: _loading == null
                        ? () => _run(email, () => vm.devLogin(email))
                        : null,
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: PTextField(
                    controller: _emailController,
                    hint: 'email@example.com',
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
                const SizedBox(width: 8),
                PButton(
                  label: '로그인',
                  expand: false,
                  variant: PButtonVariant.secondary,
                  loading: _loading == 'dev',
                  onPressed: _loading == null
                      ? () {
                          final email = _emailController.text.trim();
                          if (email.isNotEmpty) {
                            _run('dev', () => vm.devLogin(email));
                          }
                        }
                      : null,
                ),
              ],
            ),
          ],
          const SizedBox(height: 22),
          Center(
            child: Semantics(
              button: true,
              label: '이용약관 및 개인정보 처리방침 보기',
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PrivacyPolicyPage()),
                ),
                child: Text.rich(
                  TextSpan(
                    style: PTypo.caption.c(p.fgTertiary),
                    children: [
                      const TextSpan(text: '계속 진행하면 '),
                      TextSpan(
                        text: '이용약관 및 개인정보 처리방침',
                        style: PTypo.caption.copyWith(
                          color: p.fgSecondary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      const TextSpan(text: '에 동의하게 됩니다.'),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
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
    return PPressable(
      onTap: onTap,
      semanticLabel: label,
      pressedScale: 0.97,
      child: Container(
        height: 54,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(PRadius.full),
          border: border == null ? null : Border.all(color: border!),
        ),
        child: loading
            ? Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: fg),
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  const SizedBox(width: 10),
                  Text(label, style: PTypo.headline.c(fg)),
                ],
              ),
      ),
    );
  }
}
