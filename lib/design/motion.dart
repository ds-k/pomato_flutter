import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'mascot.dart';
import 'tokens.dart';

bool _reduce(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// 등장 모션: 아래에서 살짝 떠오르며 페이드 + 스케일. [index] 로 순차 지연(스태거).
class PEntrance extends StatefulWidget {
  const PEntrance({
    super.key,
    required this.child,
    this.index = 0,
    this.enabled = true,
    this.offset = 22,
    this.step = const Duration(milliseconds: 55),
    this.delay = Duration.zero,
    this.scale = 0.96,
  });

  final Widget child;
  final int index;
  final bool enabled;
  final double offset;
  final Duration step;
  final Duration delay;
  final double scale;

  @override
  State<PEntrance> createState() => _PEntranceState();
}

class _PEntranceState extends State<PEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: PMotion.slow,
    value: widget.enabled ? 0 : 1,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      _timer = Timer(
        widget.delay + widget.step * math.min(widget.index, 10),
        () {
          if (mounted) _c.forward();
        },
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduce(context)) return widget.child;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, child) {
        final t = PMotion.emphasized.transform(_c.value);
        return Opacity(
          opacity: Curves.easeOut.transform(_c.value),
          child: Transform.translate(
            offset: Offset(0, (1 - t) * widget.offset),
            child: Transform.scale(
              scale: widget.scale + (1 - widget.scale) * t,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// 원형으로 퍼지며 다음 화면을 드러내는 전환 (스플래시 → 랜딩)
class PCircleRevealRoute<T> extends PageRouteBuilder<T> {
  PCircleRevealRoute({
    required WidgetBuilder builder,
    this.center = const Alignment(0, -0.1),
  }) : super(
         transitionDuration: const Duration(milliseconds: 750),
         pageBuilder: (context, _, _) => builder(context),
         transitionsBuilder: (context, a, _, child) {
           if (_reduce(context)) {
             return FadeTransition(opacity: a, child: child);
           }
           final t = CurvedAnimation(parent: a, curve: Curves.easeInOutCubic);
           return AnimatedBuilder(
             animation: t,
             child: child,
             builder: (_, child) => ClipPath(
               clipper: _CircleClipper(t.value, center),
               child: child,
             ),
           );
         },
       );

  final Alignment center;
}

class _CircleClipper extends CustomClipper<Path> {
  _CircleClipper(this.t, this.center);
  final double t;
  final Alignment center;

  @override
  Path getClip(Size size) {
    final c = center.alongSize(size);
    final maxR = math.sqrt(size.width * size.width + size.height * size.height);
    return Path()..addOval(Rect.fromCircle(center: c, radius: maxR * t));
  }

  @override
  bool shouldReclip(_CircleClipper old) => old.t != t;
}

/// 하트/별이 터지는 파티클. [trigger] 값이 바뀔 때마다 한 번 터진다.
class PBurst extends StatefulWidget {
  const PBurst({
    super.key,
    required this.child,
    required this.trigger,
    this.color,
    this.count = 10,
    this.radius = 34,
  });

  final Widget child;
  final int trigger;
  final Color? color;
  final int count;
  final double radius;

  @override
  State<PBurst> createState() => _PBurstState();
}

class _PBurstState extends State<PBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void didUpdateWidget(PBurst old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger && !_reduce(context)) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.p.primary;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, _) => _c.value == 0 || _c.value == 1
                  ? const SizedBox.shrink()
                  : CustomPaint(
                      painter: _BurstPainter(
                        _c.value,
                        color,
                        widget.count,
                        widget.radius,
                      ),
                    ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.t, this.color, this.count, this.radius);
  final double t;
  final Color color;
  final int count;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final e = Curves.easeOutCubic.transform(t);
    final paint = Paint()..color = color.withValues(alpha: 1 - t);
    // 링
    canvas.drawCircle(
      c,
      radius * 0.4 + radius * 0.6 * e,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - t)
        ..color = color.withValues(alpha: (1 - t) * 0.6),
    );
    for (var i = 0; i < count; i++) {
      final a = i / count * math.pi * 2 + (i.isEven ? 0.2 : 0);
      final r = radius * (0.5 + 0.7 * e) * (i.isEven ? 1 : 0.8);
      canvas.drawCircle(
        c + Offset(math.cos(a), math.sin(a)) * r,
        (i.isEven ? 3.2 : 2.4) * (1 - t * 0.6),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}

/// 축하 오버레이: 포마토가 점프하고 색종이가 흩날린다 (터치는 막지 않음)
void showPCelebrate(
  BuildContext context,
  String message, {
  PomatoMood mood = PomatoMood.cheer,
}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  HapticFeedback.mediumImpact();
  late OverlayEntry entry;
  entry = OverlayEntry(
    builder: (_) =>
        _Celebrate(message: message, mood: mood, onDone: () => entry.remove()),
  );
  overlay.insert(entry);
}

class _Celebrate extends StatefulWidget {
  const _Celebrate({
    required this.message,
    required this.mood,
    required this.onDone,
  });
  final String message;
  final PomatoMood mood;
  final VoidCallback onDone;

  @override
  State<_Celebrate> createState() => _CelebrateState();
}

class _CelebrateState extends State<_Celebrate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  )..forward().whenComplete(widget.onDone);
  final _rand = math.Random(7);
  late final _pieces = List.generate(
    28,
    (i) => (
      x: _rand.nextDouble(),
      delay: _rand.nextDouble() * 0.25,
      speed: 0.7 + _rand.nextDouble() * 0.6,
      spin: (_rand.nextDouble() - 0.5) * 12,
      color: const [
        PScale.orange500,
        Color(0xFF2DB864),
        PScale.yellow,
        PScale.pink,
        PScale.blue,
      ][i % 5],
      w: 6 + _rand.nextDouble() * 6,
    ),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final reduce = _reduce(context);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final appear = Curves.elasticOut.transform((t / 0.4).clamp(0.0, 1.0));
          final fade = t > 0.8 ? 1 - (t - 0.8) / 0.2 : 1.0;
          return Opacity(
            opacity: fade,
            child: Stack(
              children: [
                if (!reduce)
                  Positioned.fill(
                    child: CustomPaint(painter: _ConfettiPainter(t, _pieces)),
                  ),
                Center(
                  child: Transform.scale(
                    scale: reduce ? 1 : appear,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        PMascot(
                          size: 120,
                          mood: widget.mood,
                          pose: PomatoPose.cheer,
                          animate: true,
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: p.bgElevated,
                            borderRadius: BorderRadius.circular(PRadius.full),
                            border: Border.all(color: p.separator),
                            boxShadow: PEdge.shadow(PEdge.neutral(p), depth: 4),
                          ),
                          child: Material(
                            type: MaterialType.transparency,
                            child: Text(
                              widget.message,
                              style: PTypo.headline.c(p.fg),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.t, this.pieces);
  final double t;
  final List<
    ({double x, double delay, double speed, double spin, Color color, double w})
  >
  pieces;

  @override
  void paint(Canvas canvas, Size size) {
    for (final c in pieces) {
      final local = ((t - c.delay) / (1 - c.delay)).clamp(0.0, 1.0);
      if (local == 0) continue;
      final y = -20 + (size.height * 0.75) * local * c.speed;
      final x = c.x * size.width + math.sin(local * 6 + c.x * 10) * 18;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(local * c.spin);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: c.w, height: c.w * 0.55),
          const Radius.circular(2),
        ),
        Paint()..color = c.color,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t;
}
