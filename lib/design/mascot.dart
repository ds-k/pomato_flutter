import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'brand/brand.dart';

/// 포마토 마스코트의 표정
enum PomatoMood {
  /// 눈웃음 (심볼과 같은 기본 얼굴)
  happy,

  /// 윙크 + 활짝 웃음
  wink,

  /// 눈 감고 크게 웃음 (완료, 축하)
  cheer,

  /// 동그란 눈 + 'O' 입 (놀람, 결과 없음)
  wow,

  /// 시무룩 (에러)
  sad,

  /// 졸림 (조용한 빈 화면)
  sleepy,

  /// 하트 눈 (관심, 후기)
  love,
}

/// 포즈 — 팔 모양과 몸의 움직임
enum PomatoPose {
  /// 팔을 내리고 숨 쉬듯 통통
  idle,

  /// 한 손 흔들기 (환영, 안내)
  wave,

  /// 두 팔 번쩍 + 점프 (축하)
  cheer,

  /// 팔 벌리고 둥실둥실 기울며 떠 있기 (랜딩 히어로)
  float,
}

/// 포마토 — 브랜드 심볼과 같은 도형으로 만든 마스코트.
///
/// 몸통·그늘·잎 + 선 3개짜리 얼굴만 쓰는 단순한 캐릭터라 작은 크기에서도 읽힌다.
/// [animate] 면 포즈에 맞게 움직인다 (=살아 있음/작업 중 신호). '동작 줄이기' 설정 시 정지.
class PMascot extends StatefulWidget {
  const PMascot({
    super.key,
    this.size = 96,
    this.mood = PomatoMood.happy,
    this.pose = PomatoPose.idle,
    this.animate = false,
    this.arms = true,
    this.semanticLabel,
  });

  final double size;
  final PomatoMood mood;
  final PomatoPose pose;
  final bool animate;

  /// 작은 크기(아이콘)에서는 팔을 숨긴다
  final bool arms;
  final String? semanticLabel;

  @override
  State<PMascot> createState() => _PMascotState();
}

class _PMascotState extends State<PMascot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void didUpdateWidget(PMascot old) {
    super.didUpdateWidget(old);
    if (widget.animate && !_c.isAnimating) _c.repeat();
    if (!widget.animate && _c.isAnimating) _c.stop();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final live = widget.animate && !reduce;
    return Semantics(
      label: widget.semanticLabel ?? '포마토',
      image: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) {
            final t = live ? _c.value : 0.0;
            final wave = math.sin(t * math.pi * 2);
            double dy = 0, rot = 0, sx = 1, sy = 1;
            if (live) {
              switch (widget.pose) {
                case PomatoPose.idle:
                case PomatoPose.wave:
                  dy = -wave * 0.03;
                  sy = 1 + wave * 0.025;
                  sx = 1 - wave * 0.02;
                case PomatoPose.cheer:
                  // 점프: 위로 튀고 착지할 때 찌그러짐
                  final j = math.sin(t * math.pi * 4).abs();
                  dy = -j * 0.12;
                  sy = 1 + (j - 0.5) * 0.08;
                  sx = 1 - (j - 0.5) * 0.06;
                case PomatoPose.float:
                  dy = -wave * 0.06;
                  rot = math.sin(t * math.pi * 2 + 0.8) * 0.12;
              }
            }
            final blink = live && t > 0.9 && t < 0.95 ? 0.15 : 1.0;
            return Transform.translate(
              offset: Offset(0, dy * widget.size),
              child: Transform.rotate(
                angle: rot + (widget.pose == PomatoPose.float ? -0.14 : 0),
                child: Transform.scale(
                  scaleX: sx,
                  scaleY: sy,
                  alignment: Alignment.bottomCenter,
                  child: CustomPaint(
                    painter: _PomatoPainter(
                      mood: widget.mood,
                      pose: widget.pose,
                      t: t,
                      blink: blink,
                      arms: widget.arms,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 마스코트 전용 색 (다크모드에서도 동일)
abstract final class PomatoColors {
  static const body = Color(0xFFFF5F02);
  static const shade = Color(0xFFE04F00);
  static const leaf = Color(0xFF2DB864);
  static const leafShade = Color(0xFF1F8F4C);
  static const face = Color(0xFF2A1810);
  static const blush = Color(0xFFFFA27A);
  static const tongue = Color(0xFFFF7A8A);
}

class _PomatoPainter extends CustomPainter {
  _PomatoPainter({
    required this.mood,
    required this.pose,
    required this.t,
    required this.blink,
    required this.arms,
  });

  final PomatoMood mood;
  final PomatoPose pose;
  final double t;
  final double blink;
  final bool arms;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    // 팔이 들어갈 여백을 위해 몸을 약간 작게
    final s = size.width / 100;
    canvas.scale(s);
    canvas.translate(50, 55);
    canvas.scale(arms ? 0.86 : 1);
    canvas.translate(-50, -55);

    if (arms) _arms(canvas);

    for (final it in kSymbolNoFace) {
      final path = brandPath(it.d);
      final color = BrandColors.normal.of(it.ink);
      if (it.isFill) {
        canvas.drawPath(path, Paint()..color = color);
      } else {
        canvas.drawPath(
          path,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = it.width
            ..strokeCap = StrokeCap.round
            ..color = color,
        );
      }
    }
    _face(canvas);
    canvas.restore();
  }

  /// 팔: 몸 뒤에서 나오는 짧은 캡슐. 각도는 '아래'가 0, 바깥으로 벌어질수록 +.
  void _arms(Canvas canvas) {
    final osc = math.sin(t * math.pi * 2 * 3);
    final (double l, double r) = switch (pose) {
      PomatoPose.idle => (20, 20),
      PomatoPose.wave => (28, 150 + osc * 22),
      PomatoPose.cheer => (150 + osc * 10, 150 - osc * 10),
      PomatoPose.float => (95 + osc * 8, 105 - osc * 8),
    };
    void arm(Offset shoulder, double deg, bool left) {
      final a = (left ? 1 : -1) * deg * math.pi / 180;
      canvas.save();
      canvas.translate(shoulder.dx, shoulder.dy);
      canvas.rotate(a);
      final rr = RRect.fromRectAndRadius(
        const Rect.fromLTWH(-6.5, -3, 13, 28),
        const Radius.circular(6.5),
      );
      canvas.drawRRect(
        rr,
        Paint()..color = left ? PomatoColors.body : PomatoColors.shade,
      );
      canvas.restore();
    }

    // 어깨는 몸통 외곽선 위 — 팔을 들어도 몸에 가려지지 않는다
    arm(const Offset(10, 63), l, true);
    arm(const Offset(90, 63), r, false);
  }

  void _face(Canvas canvas) {
    final fill = Paint()..color = PomatoColors.face;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 4.2
      ..color = PomatoColors.face;

    const le = Offset(38, 57);
    const re = Offset(62, 57);

    final blush = Paint()..color = PomatoColors.blush.withValues(alpha: 0.7);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(26, 66), width: 9, height: 5),
      blush,
    );
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(74, 66), width: 9, height: 5),
      blush,
    );

    void arcEye(Offset c, {bool up = true}) {
      final p = Path()
        ..moveTo(c.dx - 5, c.dy + (up ? 1 : -1.5))
        ..quadraticBezierTo(
          c.dx,
          c.dy + (up ? -5 : 4),
          c.dx + 5,
          c.dy + (up ? 1 : -1.5),
        );
      canvas.drawPath(p, stroke);
    }

    void dotEye(Offset c, {double r = 3.6}) {
      canvas.drawOval(
        Rect.fromCenter(center: c, width: r * 2, height: r * 2.5 * blink),
        fill,
      );
    }

    void heart(Offset c) {
      final p = Path()
        ..moveTo(c.dx, c.dy + 4.5)
        ..cubicTo(
          c.dx - 7,
          c.dy - 0.5,
          c.dx - 3.5,
          c.dy - 6.5,
          c.dx,
          c.dy - 2.5,
        )
        ..cubicTo(
          c.dx + 3.5,
          c.dy - 6.5,
          c.dx + 7,
          c.dy - 0.5,
          c.dx,
          c.dy + 4.5,
        )
        ..close();
      canvas.drawPath(p, Paint()..color = const Color(0xFFE8173B));
    }

    void smile({double w = 5, double depth = 5, double y = 66}) {
      canvas.drawPath(
        Path()
          ..moveTo(50 - w, y)
          ..quadraticBezierTo(50, y + depth, 50 + w, y),
        stroke,
      );
    }

    void openMouth({double w = 6.5, double h = 7, double y = 65}) {
      final p = Path()
        ..moveTo(50 - w, y)
        ..quadraticBezierTo(50, y + h * 1.7, 50 + w, y)
        ..close();
      canvas.drawPath(p, fill);
      canvas.save();
      canvas.clipPath(p);
      canvas.drawCircle(
        Offset(50, y + h * 1.1),
        w * 0.6,
        Paint()..color = PomatoColors.tongue,
      );
      canvas.restore();
    }

    switch (mood) {
      case PomatoMood.happy:
        arcEye(le);
        arcEye(re);
        smile();
      case PomatoMood.wink:
        dotEye(le);
        arcEye(re);
        openMouth(w: 5.5, h: 5.5);
      case PomatoMood.cheer:
        arcEye(le);
        arcEye(re);
        openMouth();
      case PomatoMood.wow:
        dotEye(le, r: 4.2);
        dotEye(re, r: 4.2);
        canvas.drawOval(
          Rect.fromCenter(center: const Offset(50, 69), width: 6, height: 7.5),
          fill,
        );
      case PomatoMood.sad:
        dotEye(le, r: 3.2);
        dotEye(re, r: 3.2);
        smile(w: 5, depth: -4, y: 70);
        canvas.drawPath(
          Path()
            ..moveTo(36, 63)
            ..quadraticBezierTo(33, 68, 36, 70)
            ..quadraticBezierTo(39, 68, 36, 63),
          Paint()..color = const Color(0xFF5AC8FA),
        );
      case PomatoMood.sleepy:
        arcEye(le, up: false);
        arcEye(re, up: false);
        canvas.drawOval(
          Rect.fromCenter(
            center: const Offset(50, 69),
            width: 4.5,
            height: 3.5,
          ),
          fill,
        );
      case PomatoMood.love:
        heart(le);
        heart(re);
        smile();
    }
  }

  @override
  bool shouldRepaint(_PomatoPainter old) =>
      old.mood != mood ||
      old.pose != pose ||
      old.t != t ||
      old.blink != blink ||
      old.arms != arms;
}

/// 마스코트가 통통 튀는 로딩 표시 — "지금 일하는 중" 신호
class PMascotLoader extends StatelessWidget {
  const PMascotLoader({super.key, this.size = 56, this.label});

  final double size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label ?? '불러오는 중',
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PMascot(
            size: size,
            animate: true,
            pose: PomatoPose.cheer,
            mood: PomatoMood.happy,
            arms: size >= 40,
          ),
          SizedBox(height: size * 0.06),
          Container(
            width: size * 0.5,
            height: size * 0.08,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(size),
            ),
          ),
        ],
      ),
    );
  }
}
