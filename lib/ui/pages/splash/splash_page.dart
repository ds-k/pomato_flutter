import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../layout/layout_page.dart';
import '../login/login_page.dart';

/// 스플래시: 심볼이 떨어져 통통 튀고 → 워드마크가 한 획씩 쓰이고 → 태그라인.
/// 비로그인이면 원형으로 퍼지며 랜딩이 드러난다.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    await Future.wait([
      ref.read(sessionProvider.notifier).restore(),
      Future<void>.delayed(const Duration(milliseconds: 2100)),
    ]);
    if (!mounted) return;
    final nav = Navigator.of(context);
    if (ref.read(sessionProvider).isLoggedIn) {
      nav.pushReplacement(
        PageRouteBuilder(
          transitionDuration: PMotion.slow,
          pageBuilder: (_, _, _) => const LayoutPage(),
          transitionsBuilder: (_, a, _, child) =>
              FadeTransition(opacity: a, child: child),
        ),
      );
    } else {
      nav.pushReplacement(
        PCircleRevealRoute(builder: (_) => const LoginPage(intro: true)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PScale.orange500,
      body: Center(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            // 0~0.45: 위에서 떨어져 바운스, 착지 순간 찌그러짐
            final drop = Curves.bounceOut.transform((t / 0.45).clamp(0.0, 1.0));
            final land = (t > 0.28 && t < 0.42)
                ? _pulse((t - 0.28) / 0.14)
                : 0.0;
            final tag = Curves.easeOut.transform(
              ((t - 0.7) / 0.3).clamp(0.0, 1.0),
            );
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Transform.translate(
                  offset: Offset(0, -260 * (1 - drop)),
                  child: Transform.scale(
                    scaleX: 1 + land * 0.12,
                    scaleY: 1 - land * 0.12,
                    alignment: Alignment.bottomCenter,
                    child: const PBrandSymbol(
                      size: 132,
                      colors: BrandColors.reversed,
                    ),
                  ),
                ),
                const SizedBox(height: 26),
                const PWordmark(
                  height: 48,
                  colors: BrandColors.reversed,
                  animate: true,
                  delay: Duration(milliseconds: 520),
                ),
                const SizedBox(height: 16),
                Opacity(
                  opacity: tag,
                  child: Transform.translate(
                    offset: Offset(0, 10 * (1 - tag)),
                    child: Text(
                      '작은 일도 부담 없이',
                      style: PTypo.callout.c(
                        Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

double _pulse(double x) =>
    x <= 0 || x >= 1 ? 0 : (x < 0.5 ? x * 2 : (1 - x) * 2);
