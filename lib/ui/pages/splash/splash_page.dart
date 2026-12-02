import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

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
      Future.delayed(const Duration(milliseconds: 1200)),
    ]);
    if (!mounted) return;
    final loggedIn = ref.read(sessionProvider).isLoggedIn;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: PMotion.normal,
        pageBuilder: (_, __, ___) => loggedIn ? const LayoutPage() : const LoginPage(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PColors.primary,
      body: Center(child: SvgPicture.asset('assets/images/splash/splash_logo.svg')),
    );
  }
}
