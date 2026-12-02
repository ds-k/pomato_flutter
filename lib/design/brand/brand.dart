import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:path_parsing/path_parsing.dart';

import '../tokens.dart';

part 'brand_paths.g.dart';

/// 브랜드 도형의 색 역할
enum BrandInk { body, shade, leaf, leafShade, ink, white }

/// 브랜드 지오메트리 한 조각 (tool/brand/build_brand.py 가 생성)
class BrandStroke {
  const BrandStroke.fill(this.d, this.ink)
    : width = 0,
      isFill = true,
      isSymbol = false,
      x = 0,
      y = 0,
      size = 0;
  const BrandStroke.stroke(this.d, this.ink, this.width)
    : isFill = false,
      isSymbol = false,
      x = 0,
      y = 0,
      size = 0;
  const BrandStroke.symbol({
    required this.x,
    required this.y,
    required this.size,
  }) : d = '',
       ink = BrandInk.body,
       width = 0,
       isFill = false,
       isSymbol = true;

  final String d;
  final BrandInk ink;
  final double width;
  final bool isFill;
  final bool isSymbol;
  final double x;
  final double y;
  final double size;
}

/// 브랜드 컬러. [reversed] 는 오렌지 배경 위 버전 (흰 몸통, 오렌지 얼굴/글자 흰색)
class BrandColors {
  const BrandColors({
    required this.body,
    required this.shade,
    required this.leaf,
    required this.leafShade,
    required this.ink,
    required this.letter,
  });

  final Color body;
  final Color shade;
  final Color leaf;
  final Color leafShade;

  /// 심볼 얼굴
  final Color ink;

  /// 워드마크 글자
  final Color letter;

  static const normal = BrandColors(
    body: Color(0xFFFF5F02),
    shade: Color(0xFFE04F00),
    leaf: Color(0xFF2DB864),
    leafShade: Color(0xFF1F8F4C),
    ink: Color(0xFF2A1810),
    letter: Color(0xFF2A1810),
  );

  static const reversed = BrandColors(
    body: Colors.white,
    shade: Color(0xFFFFE0CC),
    leaf: Color(0xFF2DB864),
    leafShade: Color(0xFF1F8F4C),
    ink: Color(0xFFFF5F02),
    letter: Colors.white,
  );

  /// 다크 모드: 글자만 흰색
  static const onDark = BrandColors(
    body: Color(0xFFFF6A14),
    shade: Color(0xFFE04F00),
    leaf: Color(0xFF2DB864),
    leafShade: Color(0xFF1F8F4C),
    ink: Color(0xFF2A1810),
    letter: Colors.white,
  );

  Color of(BrandInk ink, {bool inSymbol = true}) => switch (ink) {
    BrandInk.body => body,
    BrandInk.shade => shade,
    BrandInk.leaf => leaf,
    BrandInk.leafShade => leafShade,
    BrandInk.ink => inSymbol ? this.ink : letter,
    BrandInk.white => Colors.white,
  };

  static BrandColors auto(BuildContext context) =>
      context.p.isDark ? onDark : normal;
}

class _PathBuilder extends PathProxy {
  final path = Path();
  @override
  void moveTo(double x, double y) => path.moveTo(x, y);
  @override
  void lineTo(double x, double y) => path.lineTo(x, y);
  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);
  @override
  void close() => path.close();
}

final _cache = <String, Path>{};
Path brandPath(String d) => _cache.putIfAbsent(d, () {
  final b = _PathBuilder();
  writeSvgPathDataToPath(d, b);
  return b.path;
});

/// 브랜드 도형을 그리는 페인터.
///
/// [progress] 0→1 로 '쓰기' 애니메이션: 획은 순서대로 그려지고(트림 패스),
/// 심볼은 탄성 있게 튀어나온다. 1 이면 완성된 로고.
class BrandPainter extends CustomPainter {
  BrandPainter({
    required this.items,
    required this.box,
    required this.colors,
    this.progress = 1,
    this.inSymbol = false,
  });

  final List<BrandStroke> items;
  final Rect box;
  final BrandColors colors;
  final double progress;
  final bool inSymbol;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / box.width, size.height / box.height);
    canvas.save();
    canvas.translate(
      (size.width - box.width * scale) / 2,
      (size.height - box.height * scale) / 2,
    );
    canvas.scale(scale);
    canvas.translate(-box.left, -box.top);
    _draw(canvas, items, progress, inSymbol);
    canvas.restore();
  }

  void _draw(
    Canvas canvas,
    List<BrandStroke> items,
    double progress,
    bool inSymbol,
  ) {
    final n = items.length;
    for (var i = 0; i < n; i++) {
      final it = items[i];
      // 항목별 시간 창: 앞에서부터 차례로 겹치며 진행
      final start = n == 1 ? 0.0 : i / n * 0.6;
      final local = progress >= 1
          ? 1.0
          : ((progress - start) / 0.4).clamp(0.0, 1.0);
      if (local <= 0) continue;

      if (it.isSymbol) {
        final s = it.size / 100;
        final pop = progress >= 1 ? 1.0 : Curves.elasticOut.transform(local);
        canvas.save();
        canvas.translate(it.x + 50 * s, it.y + 60 * s);
        canvas.scale(s * pop);
        canvas.translate(-50, -60);
        _draw(canvas, kSymbol, 1, true);
        canvas.restore();
        continue;
      }

      final path = brandPath(it.d);
      final color = colors.of(it.ink, inSymbol: inSymbol);
      if (it.isFill) {
        canvas.drawPath(
          path,
          Paint()
            ..color = color.withValues(alpha: Curves.easeOut.transform(local)),
        );
      } else {
        final paint = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = it.width
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = color;
        if (local >= 1) {
          canvas.drawPath(path, paint);
        } else {
          final t = Curves.easeInOutCubic.transform(local);
          final trimmed = Path();
          for (final m in path.computeMetrics()) {
            trimmed.addPath(m.extractPath(0, m.length * t), Offset.zero);
          }
          canvas.drawPath(trimmed, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(BrandPainter old) =>
      old.progress != progress || old.colors != colors || old.items != items;
}

/// 포마토 심볼 (앱 아이콘/파비콘/작은 로고)
class PBrandSymbol extends StatelessWidget {
  const PBrandSymbol({
    super.key,
    this.size = 40,
    this.colors,
    this.face = true,
  });

  final double size;
  final BrandColors? colors;
  final bool face;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '포마토',
      image: true,
      child: CustomPaint(
        size: Size.square(size),
        painter: BrandPainter(
          items: face ? kSymbol : kSymbolNoFace,
          box: kSymbolBox,
          colors: colors ?? BrandColors.auto(context),
          inSymbol: true,
        ),
      ),
    );
  }
}

enum WordmarkScript { latin, hangul }

/// 포마토 워드마크. [animate] 면 획을 순서대로 쓰며 나타난다.
class PWordmark extends StatefulWidget {
  const PWordmark({
    super.key,
    this.script = WordmarkScript.hangul,
    this.height = 32,
    this.colors,
    this.animate = false,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 1400),
  });

  final WordmarkScript script;
  final double height;
  final BrandColors? colors;
  final bool animate;
  final Duration delay;
  final Duration duration;

  @override
  State<PWordmark> createState() => _PWordmarkState();
}

class _PWordmarkState extends State<PWordmark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
    value: widget.animate ? 0 : 1,
  );

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      Future.delayed(widget.delay, () => mounted ? _c.forward() : null);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final latin = widget.script == WordmarkScript.latin;
    final box = latin ? kLatinBox : kHangulBox;
    final items = latin ? kLatin : kHangul;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return Semantics(
      label: latin ? 'pomato' : '포마토',
      image: true,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          size: Size(widget.height * box.width / box.height, widget.height),
          painter: BrandPainter(
            items: items,
            box: box,
            colors: widget.colors ?? BrandColors.auto(context),
            progress: reduce ? 1 : _c.value,
          ),
        ),
      ),
    );
  }
}

/// 심볼 + 한글 워드마크 가로 조합
class PLogoLockup extends StatelessWidget {
  const PLogoLockup({
    super.key,
    this.height = 30,
    this.colors,
    this.animate = false,
  });

  final double height;
  final BrandColors? colors;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        PBrandSymbol(size: height * 1.45, colors: colors),
        SizedBox(width: height * 0.28),
        PWordmark(height: height, colors: colors, animate: animate),
      ],
    );
  }
}
