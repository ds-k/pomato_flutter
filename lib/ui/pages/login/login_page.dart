import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../layout/layout_page.dart';
import 'widget/login_bottom_sheet.dart';

class _Message {
  const _Message(this.title, this.body, this.mood, this.pose);
  final String title;
  final String body;
  final PomatoMood mood;
  final PomatoPose pose;
}

/// 랜딩: 구름 위에 둥실 떠 있는 포마토 + 바뀌는 헤드라인 + CTA
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key, this.intro = false});

  /// 스플래시에서 넘어왔을 때 등장 모션 재생
  final bool intro;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage>
    with TickerProviderStateMixin {
  static const _messages = [
    _Message(
      '작은 일도\n부담 없이 맡겨요',
      '로고, 상세페이지, 간단한 개발까지\n소규모 외주를 쉽고 빠르게',
      PomatoMood.happy,
      PomatoPose.float,
    ),
    _Message(
      '딱 맞는 프리랜서를\n바로 만나요',
      '지원서와 후기를 비교하고\n채팅으로 바로 이야기해요',
      PomatoMood.love,
      PomatoPose.wave,
    ),
    _Message(
      '완료까지\n포마토가 함께해요',
      '진행 상황을 한눈에 보고\n끝나면 서로 후기를 남겨요',
      PomatoMood.cheer,
      PomatoPose.cheer,
    ),
  ];

  int _index = 0;
  Timer? _timer;
  late final AnimationController _clouds = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 24),
  )..repeat();
  String? _loading;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 3600), (_) {
      if (mounted) setState(() => _index = (_index + 1) % _messages.length);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _clouds.dispose();
    super.dispose();
  }

  Duration _d(int ms) => widget.intro
      ? Duration(milliseconds: 250 + ms)
      : Duration(milliseconds: ms ~/ 3);

  Future<void> _social(String key, Future<void> Function() action) async {
    setState(() => _loading = key);
    try {
      await action();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LayoutPage()),
        (_) => false,
      );
    } catch (e) {
      if (mounted) {
        final s = e.toString();
        showPToast(
          context,
          s.contains('취소') ? '로그인이 취소되었어요' : '로그인에 실패했어요. 다시 시도해주세요',
          icon: Icons.error_rounded,
        );
      }
    } finally {
      if (mounted) setState(() => _loading = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final m = _messages[_index];
    final peach = p.isDark ? const Color(0xFF2B1709) : const Color(0xFFFFE8D6);
    final vm = ref.read(sessionProvider.notifier);
    final mq = MediaQuery.of(context);

    return Scaffold(
      backgroundColor: p.bg,
      body: Column(
        children: [
          // ── 히어로: 피치 배경 + 반짝이 + 떠 있는 포마토 + 흘러가는 구름 ──
          Expanded(
            child: ColoredBox(
              color: peach,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: mq.padding.top + 14,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: PWordmark(
                        script: WordmarkScript.latin,
                        height: 34,
                        animate: widget.intro,
                        delay: _d(0),
                      ),
                    ),
                  ),
                  ..._sparkles(mq.padding.top),
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _clouds,
                      builder: (_, _) => CustomPaint(
                        painter: _CloudsPainter(
                          _clouds.value,
                          Colors.white.withValues(
                            alpha: p.isDark ? 0.08 : 0.55,
                          ),
                          p.bg,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 36,
                    child: Center(
                      child: PEntrance(
                        delay: _d(250),
                        offset: 80,
                        scale: 0.6,
                        child: AnimatedSwitcher(
                          duration: PMotion.slow,
                          switchInCurve: Curves.elasticOut,
                          transitionBuilder: (c, a) => ScaleTransition(
                            scale: Tween(begin: 0.7, end: 1.0).animate(a),
                            child: FadeTransition(opacity: a, child: c),
                          ),
                          child: PMascot(
                            key: ValueKey(_index),
                            size: math.min(220, mq.size.height * 0.26),
                            mood: m.mood,
                            pose: m.pose,
                            animate: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // ── 본문 ──
          Padding(
            padding: EdgeInsets.fromLTRB(24, 4, 24, mq.padding.bottom + 12),
            child: Column(
              children: [
                PEntrance(
                  delay: _d(420),
                  child: SizedBox(
                    height: 132,
                    child: AnimatedSwitcher(
                      duration: PMotion.slow,
                      transitionBuilder: (c, a) => FadeTransition(
                        opacity: a,
                        child: SlideTransition(
                          position:
                              Tween(
                                begin: const Offset(0, 0.25),
                                end: Offset.zero,
                              ).animate(
                                CurvedAnimation(
                                  parent: a,
                                  curve: PMotion.emphasized,
                                ),
                              ),
                          child: c,
                        ),
                      ),
                      child: Column(
                        key: ValueKey(_index),
                        children: [
                          Text(
                            m.title,
                            style: PTypo.title1.copyWith(
                              color: p.fg,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            m.body,
                            style: PTypo.subhead.c(p.fgSecondary),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _Dots(index: _index, count: _messages.length),
                const SizedBox(height: 18),
                PEntrance(
                  delay: _d(560),
                  child: Row(
                    children: [
                      Expanded(
                        child: PButton(
                          label: '둘러보기',
                          variant: PButtonVariant.outline,
                          onPressed: () => Navigator.of(context)
                              .pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (_) => const LayoutPage(),
                                ),
                                (_) => false,
                              ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PButton(
                          label: '시작하기',
                          onPressed: () => showLoginBottomSheet(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                PEntrance(
                  delay: _d(680),
                  child: Row(
                    children: [
                      Expanded(child: Divider(color: p.separator)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text('또는', style: PTypo.caption.c(p.fgTertiary)),
                      ),
                      Expanded(child: Divider(color: p.separator)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                PEntrance(
                  delay: _d(780),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _SocialSquare(
                        label: 'Google로 계속하기',
                        loading: _loading == 'google',
                        onTap: _loading == null
                            ? () => _social('google', vm.signInWithGoogle)
                            : null,
                        child: SvgPicture.asset(
                          'assets/images/login/google_logo.svg',
                          height: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      _SocialSquare(
                        label: 'Apple로 계속하기',
                        loading: _loading == 'apple',
                        onTap: _loading == null
                            ? () => _social('apple', vm.signInWithApple)
                            : null,
                        child: Icon(Icons.apple, size: 26, color: p.fg),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _sparkles(double top) {
    const spots = [
      (0.12, 0.30, 14.0, 0),
      (0.84, 0.24, 18.0, 400),
      (0.76, 0.56, 10.0, 900),
      (0.2, 0.62, 12.0, 1300),
    ];
    return [
      for (final (x, y, size, delay) in spots)
        Positioned.fill(
          child: Align(
            alignment: Alignment(x * 2 - 1, y * 2 - 1),
            child: _Sparkle(
              size: size,
              delay: Duration(milliseconds: delay),
            ),
          ),
        ),
    ];
  }
}

class _Dots extends StatelessWidget {
  const _Dots({required this.index, required this.count});
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        count,
        (i) => AnimatedContainer(
          duration: PMotion.normal,
          curve: PMotion.emphasized,
          width: index == i ? 20 : 6,
          height: 6,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            color: index == i ? p.primary : p.fillStrong,
            borderRadius: BorderRadius.circular(9),
          ),
        ),
      ),
    );
  }
}

class _SocialSquare extends StatelessWidget {
  const _SocialSquare({
    required this.label,
    required this.child,
    required this.onTap,
    this.loading = false,
  });
  final String label;
  final Widget child;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return PPressable(
      onTap: onTap,
      semanticLabel: label,
      pressedScale: 1,
      builder: (pressed) => AnimatedContainer(
        duration: PMotion.fast,
        width: 64,
        height: 52,
        transform: Matrix4.translationValues(0, pressed ? 2 : 0, 0),
        decoration: BoxDecoration(
          color: p.bgElevated,
          borderRadius: BorderRadius.circular(PRadius.md),
          border: Border.all(color: p.separator, width: 1.2),
          boxShadow: PEdge.shadow(PEdge.neutral(p), depth: pressed ? 1 : 3),
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : child,
        ),
      ),
    );
  }
}

/// 반짝이는 4각 별
class _Sparkle extends StatefulWidget {
  const _Sparkle({required this.size, required this.delay});
  final double size;
  final Duration delay;

  @override
  State<_Sparkle> createState() => _SparkleState();
}

class _SparkleState extends State<_Sparkle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.repeat(reverse: true);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Transform.rotate(
          angle: _c.value * 0.6,
          child: Transform.scale(
            scale: 0.55 + 0.45 * Curves.easeInOut.transform(_c.value),
            child: CustomPaint(
              size: Size.square(widget.size),
              painter: _SparklePainter(context.p.primary),
            ),
          ),
        ),
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  _SparklePainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    final path = Path()
      ..moveTo(w / 2, 0)
      ..quadraticBezierTo(w * 0.56, h * 0.44, w, h / 2)
      ..quadraticBezierTo(w * 0.56, h * 0.56, w / 2, h)
      ..quadraticBezierTo(w * 0.44, h * 0.56, 0, h / 2)
      ..quadraticBezierTo(w * 0.44, h * 0.44, w / 2, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_SparklePainter old) => old.color != color;
}

/// 흘러가는 플랫 구름 2겹(패럴랙스) + 본문 배경과 이어지는 앞 구름
class _CloudsPainter extends CustomPainter {
  _CloudsPainter(this.t, this.back, this.front);
  final double t;
  final Color back;
  final Color front;

  void _cloud(Canvas canvas, Offset o, double s, Paint paint) {
    for (final (dx, dy, r) in const [
      (0.0, 0.0, 28.0),
      (30.0, -14.0, 34.0),
      (66.0, -4.0, 28.0),
      (92.0, 6.0, 20.0),
      (-24.0, 8.0, 20.0),
    ]) {
      canvas.drawCircle(o + Offset(dx, dy) * s, r * s, paint);
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(o.dx - 44 * s, o.dy, 156 * s, 26 * s),
        Radius.circular(13 * s),
      ),
      paint,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final back = Paint()..color = this.back;
    // 뒤 구름: 천천히 오른쪽으로
    final shift = t * (w + 300);
    for (final (x, y, s) in [
      (0.1, 0.36, 0.8),
      (0.65, 0.22, 0.6),
      (1.2, 0.46, 0.9),
    ]) {
      final px = (x * w + shift) % (w + 300) - 150;
      _cloud(canvas, Offset(px, y * h), s, back);
    }
    // 앞 구름 언덕: 본문 흰 배경과 자연스럽게 이어진다 (살짝 출렁임)
    final front = Paint()..color = this.front;
    final wob = math.sin(t * math.pi * 2 * 2) * 4;
    final path = Path()..moveTo(0, h);
    path.lineTo(0, h - 48);
    final bumps = [
      (0.0, 50.0),
      (0.2, 70.0),
      (0.42, 46.0),
      (0.62, 76.0),
      (0.84, 52.0),
      (1.05, 64.0),
    ];
    for (var i = 0; i < bumps.length - 1; i++) {
      final (x0, r0) = bumps[i];
      final (x1, r1) = bumps[i + 1];
      path.quadraticBezierTo(
        (x0 + x1) / 2 * w,
        h - (r0 + r1) / 2 - 34 + (i.isEven ? wob : -wob),
        x1 * w,
        h - r1 * 0.55,
      );
    }
    path
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(path, front);
  }

  @override
  bool shouldRepaint(_CloudsPainter old) =>
      old.t != t || old.back != back || old.front != front;
}
