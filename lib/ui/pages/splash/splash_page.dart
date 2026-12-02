import 'package:flutter_riverpod/flutter_riverpod.dart';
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
      backgroundColor: PScale.orange500,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 주황 배경 위에서 캐릭터가 보이도록 흰 원 위에 올린다
            Container(
              width: 148,
              height: 148,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: PEdge.shadow(PScale.orange700, depth: 6),
              ),
              child: const Center(child: PMascot(size: 112, mood: PomatoMood.wink, animate: true)),
            ),
            const SizedBox(height: 22),
            Text('포마토', style: PTypo.largeTitle.copyWith(color: Colors.white, fontSize: 36)),
            const SizedBox(height: 4),
            Text('작은 일도 부담 없이', style: PTypo.callout.c(Colors.white.withValues(alpha: 0.85))),
          ],
        ),
      ),
    );
  }
}
