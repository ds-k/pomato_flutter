import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../layout/layout_page.dart';
import '../login/login_page.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await Future.wait([
      ref.read(sessionProvider.notifier).restore(),
      Future<void>.delayed(const Duration(milliseconds: 1100)),
    ]);
    if (!mounted) return;
    final loggedIn = ref.read(sessionProvider).isLoggedIn;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: PMotion.slow,
        pageBuilder: (_, _, _) => loggedIn ? const LayoutPage() : const LoginPage(),
        transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [PScale.orange400, PScale.orange500, PScale.orange600],
          ),
        ),
        child: Center(child: SvgPicture.asset('assets/images/splash/splash_logo.svg', semanticsLabel: '포마토')),
      ),
    );
  }
}
