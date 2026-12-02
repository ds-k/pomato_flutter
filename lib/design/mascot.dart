import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// 포마토 마스코트의 표정
enum PomatoMood {
  /// 기본 미소
  happy,

  /// 윙크 + 활짝 웃음 (환영, 로그인 유도)
  wink,

  /// 눈을 감고 크게 웃음 (완료, 축하)
  cheer,

  /// 동그란 눈 + 'O' 입 (검색 결과 없음, 놀람)
  wow,

  /// 시무룩 (에러)
  sad,

  /// 졸림 (조용한 빈 화면)
  sleepy,

  /// 하트 눈 (관심, 후기)
  love,
}

/// 포마토 — 감자처럼 울퉁불퉁한 토마토 캐릭터.
///
/// 작은 크기에서도 읽히도록 3가지 톤(몸통/그늘/잎) + 얼굴만으로 구성한 플랫 캐릭터.
/// 그라데이션·외곽선 없이, 오른쪽 아래의 단색 그늘(엣지)로만 입체감을 준다.
/// [animate] 가 true 면 숨 쉬듯 통통 튀고 가끔 눈을 깜빡인다 (=살아 있음/작업 중 신호).
class PMascot extends StatefulWidget {
  const PMascot({super.key, this.size = 96, this.mood = PomatoMood.happy, this.animate = false, this.semanticLabel});

  final double size;
  final PomatoMood mood;
  final bool animate;
  final String? semanticLabel;

  @override
  State<PMascot> createState() => _PMascotState();
}

class _PMascotState extends State<PMascot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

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
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      label: widget.semanticLabel ?? '포마토',
      image: true,
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (_, _) {
            final t = (widget.animate && !reduceMotion) ? _c.value : 0.0;
            // 통통: 위아래로 튀면서 살짝 찌그러짐
            final wave = math.sin(t * math.pi * 2);
            final bob = widget.animate && !reduceMotion ? wave * widget.size * 0.03 : 0.0;
            final squash = widget.animate && !reduceMotion ? 1 + wave * 0.025 : 1.0;
            // 깜빡임: 주기 끝 무렵 0.12초 정도
            final blink = t > 0.9 && t < 0.95 ? 0.12 : 1.0;
            return Transform.translate(
              offset: Offset(0, -bob),
              child: Transform.scale(
                scaleX: 2 - squash,
                scaleY: squash,
                alignment: Alignment.bottomCenter,
                child: CustomPaint(painter: _PomatoPainter(mood: widget.mood, blink: blink)),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 브랜드 컬러 (마스코트 전용 — 다크모드에서도 동일)
abstract final class PomatoColors {
  static const body = Color(0xFFFF5F02);
  static const shade = Color(0xFFD94A00);
  static const highlight = Color(0xFFFF8A45);
  static const leaf = Color(0xFF2DB864);
  static const leafShade = Color(0xFF1F8F4C);
  static const face = Color(0xFF2A1810);
  static const blush = Color(0xFFFFB3A0);
  static const tongue = Color(0xFFFF7A8A);
}

class _PomatoPainter extends CustomPainter {
  _PomatoPainter({required this.mood, required this.blink});

  final PomatoMood mood;
  final double blink;

  static Path body() => Path()
    ..moveTo(50, 24)
    ..cubicTo(73, 21, 90, 37, 89, 59)
    ..cubicTo(88, 81, 71, 94, 50, 93)
    ..cubicTo(29, 92, 11, 80, 12, 58)
    ..cubicTo(12, 38, 27, 26, 50, 24)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final fill = Paint()..isAntiAlias = true;

    // 몸통 + 단색 그늘(엣지): 그늘을 먼저 칠하고 본체를 좌상단으로 밀어 덮는다
    final b = body();
    canvas.save();
    canvas.clipPath(b);
    canvas.drawPath(b, fill..color = PomatoColors.shade);
    canvas.drawPath(b.shift(const Offset(-4, -5)), fill..color = PomatoColors.body);
    canvas.restore();

    // 하이라이트 (단색)
    canvas.save();
    canvas.translate(31, 39);
    canvas.rotate(-0.6);
    canvas.drawOval(const Rect.fromLTWH(-6, -3, 12, 6), fill..color = PomatoColors.highlight);
    canvas.restore();

    // 감자 주근깨
    fill.color = PomatoColors.shade;
    canvas.drawCircle(const Offset(70, 73), 1.7, fill);
    canvas.drawCircle(const Offset(75, 67), 1.2, fill);
    canvas.drawCircle(const Offset(27, 74), 1.4, fill);

    _leaves(canvas);
    _face(canvas);
    canvas.restore();
  }

  void _leaves(Canvas canvas) {
    final fill = Paint()..isAntiAlias = true;
    // 꼭지
    final stem = Path()
      ..moveTo(48.5, 25)
      ..quadraticBezierTo(47.5, 16, 51.5, 11)
      ..lineTo(54, 12.5)
      ..quadraticBezierTo(51, 17, 52, 25)
      ..close();
    canvas.drawPath(stem, fill..color = PomatoColors.leafShade);

    const center = Offset(50, 25);
    for (final (deg, len) in const [(-165.0, 15.0), (-118.0, 13.0), (-62.0, 13.0), (-15.0, 15.0)]) {
      final a = deg * math.pi / 180;
      final dir = Offset(math.cos(a), math.sin(a));
      final normal = Offset(-dir.dy, dir.dx);
      final tip = center + dir * len;
      final mid = center + dir * (len * 0.5);
      final leaf = Path()
        ..moveTo(center.dx, center.dy)
        ..quadraticBezierTo((mid + normal * 4.2).dx, (mid + normal * 4.2).dy, tip.dx, tip.dy)
        ..quadraticBezierTo((mid - normal * 4.2).dx, (mid - normal * 4.2).dy, center.dx, center.dy)
        ..close();
      canvas.drawPath(leaf, fill..color = deg < -90 ? PomatoColors.leafShade : PomatoColors.leaf);
    }
    canvas.drawCircle(center, 3.2, fill..color = PomatoColors.leaf);
  }

  void _face(Canvas canvas) {
    final fill = Paint()
      ..isAntiAlias = true
      ..color = PomatoColors.face;
    final stroke = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 2.6
      ..color = PomatoColors.face;

    const le = Offset(38, 54);
    const re = Offset(62, 54);

    // 볼터치
    final blush = Paint()..color = PomatoColors.blush;
    canvas.drawOval(Rect.fromCenter(center: const Offset(28.5, 63), width: 9, height: 5), blush);
    canvas.drawOval(Rect.fromCenter(center: const Offset(71.5, 63), width: 9, height: 5), blush);

    void dotEye(Offset c, {double w = 6.4, double h = 9}) {
      canvas.drawOval(Rect.fromCenter(center: c, width: w, height: h * blink), fill);
      if (blink > 0.5) {
        canvas.drawCircle(c + Offset(-w * 0.2, -h * 0.22), w * 0.24, Paint()..color = Colors.white);
      }
    }

    void closedEye(Offset c, {bool up = true}) {
      final p = Path()
        ..moveTo(c.dx - 4, c.dy + (up ? 1.5 : -1))
        ..quadraticBezierTo(c.dx, c.dy + (up ? -4 : 3.5), c.dx + 4, c.dy + (up ? 1.5 : -1));
      canvas.drawPath(p, stroke);
    }

    void heartEye(Offset c) {
      final p = Path()
        ..moveTo(c.dx, c.dy + 4)
        ..cubicTo(c.dx - 6.5, c.dy - 0.5, c.dx - 3.5, c.dy - 6, c.dx, c.dy - 2.5)
        ..cubicTo(c.dx + 3.5, c.dy - 6, c.dx + 6.5, c.dy - 0.5, c.dx, c.dy + 4)
        ..close();
      canvas.drawPath(p, Paint()..color = const Color(0xFFE8173B));
    }

    void smile({double w = 6, double depth = 6, double y = 63}) {
      final p = Path()
        ..moveTo(50 - w, y)
        ..quadraticBezierTo(50, y + depth, 50 + w, y);
      canvas.drawPath(p, stroke);
    }

    void openMouth({double w = 7, double h = 8, double y = 62}) {
      final p = Path()
        ..moveTo(50 - w, y)
        ..quadraticBezierTo(50, y + h * 1.6, 50 + w, y)
        ..close();
      canvas.drawPath(p, fill);
      canvas.save();
      canvas.clipPath(p);
      canvas.drawCircle(Offset(50, y + h), w * 0.62, Paint()..color = PomatoColors.tongue);
      canvas.restore();
    }

    switch (mood) {
      case PomatoMood.happy:
        dotEye(le);
        dotEye(re);
        smile();
      case PomatoMood.wink:
        dotEye(le);
        closedEye(re);
        openMouth(w: 6, h: 6.5);
      case PomatoMood.cheer:
        closedEye(le);
        closedEye(re);
        openMouth();
      case PomatoMood.wow:
        dotEye(le, w: 7.5, h: 10);
        dotEye(re, w: 7.5, h: 10);
        canvas.drawOval(Rect.fromCenter(center: const Offset(50, 66), width: 6, height: 7.5), fill);
      case PomatoMood.sad:
        dotEye(le, w: 5.6, h: 7.6);
        dotEye(re, w: 5.6, h: 7.6);
        stroke.strokeWidth = 2.2;
        canvas.drawLine(const Offset(33, 45.5), const Offset(40.5, 43.5), stroke);
        canvas.drawLine(const Offset(67, 45.5), const Offset(59.5, 43.5), stroke);
        stroke.strokeWidth = 2.6;
        smile(w: 5, depth: -4, y: 68);
        // 눈물
        final tear = Path()
          ..moveTo(36, 60)
          ..quadraticBezierTo(33, 65, 36, 67)
          ..quadraticBezierTo(39, 65, 36, 60)
          ..close();
        canvas.drawPath(tear, Paint()..color = const Color(0xFF5AC8FA));
      case PomatoMood.sleepy:
        closedEye(le, up: false);
        closedEye(re, up: false);
        canvas.drawOval(Rect.fromCenter(center: const Offset(50, 66), width: 4.5, height: 3.5), fill);
      case PomatoMood.love:
        heartEye(le);
        heartEye(re);
        smile();
    }
  }

  @override
  bool shouldRepaint(_PomatoPainter old) => old.mood != mood || old.blink != blink;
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
          PMascot(size: size, animate: true, mood: PomatoMood.happy),
          SizedBox(height: size * 0.08),
          // 바닥 그림자 (단색)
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
