import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Liquid Glass 재질의 종류
enum PGlassStyle {
  /// 기본 유리: 배경을 흐리고 채도를 끌어올린 반투명 표면
  regular,

  /// 투명도가 높은 유리 (사진/컬러 배경 위)
  clear,

  /// 브랜드 컬러가 스며든 유리 (주요 액션)
  tinted,
}

/// iOS 26 Liquid Glass 재질.
///
/// 1) 뒤 콘텐츠를 blur + 채도 증폭(vibrancy) 2) 위→아래 광택 그라데이션
/// 3) 빛을 받는 쪽이 밝은 스펙큘러 림 4) 부드러운 그림자로 떠 있는 느낌을 만든다.
/// 모든 렌더러(Impeller/Skia/Web)에서 동작하도록 셰이더 없이 구성했다.
class PGlass extends StatelessWidget {
  const PGlass({
    super.key,
    required this.child,
    this.borderRadius,
    this.circle = false,
    this.padding,
    this.style = PGlassStyle.regular,
    this.tint,
    this.blurSigma = 18,
    this.shadow = true,
    this.width,
    this.height,
  });

  final Widget child;

  /// null 이면 캡슐(완전 둥근) 형태
  final BorderRadius? borderRadius;
  final bool circle;
  final EdgeInsetsGeometry? padding;
  final PGlassStyle style;

  /// tinted 스타일의 색 (기본: primary)
  final Color? tint;
  final double blurSigma;
  final bool shadow;
  final double? width;
  final double? height;

  static final _saturate = _saturation(1.7);

  static ColorFilter _saturation(double s) {
    const r = 0.2126, g = 0.7152, b = 0.0722;
    return ColorFilter.matrix(<double>[
      r * (1 - s) + s, g * (1 - s), b * (1 - s), 0, 0, //
      r * (1 - s), g * (1 - s) + s, b * (1 - s), 0, 0, //
      r * (1 - s), g * (1 - s), b * (1 - s) + s, 0, 0, //
      0, 0, 0, 1, 0,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final radius = circle
        ? null
        : (borderRadius ?? BorderRadius.circular(PRadius.full));

    final Color base;
    final double sheen;
    switch (style) {
      case PGlassStyle.regular:
        base = p.glassTint;
        sheen = p.isDark ? 0.10 : 0.35;
      case PGlassStyle.clear:
        base = p.glassTint.withValues(alpha: p.glassTint.a * 0.45);
        sheen = p.isDark ? 0.08 : 0.22;
      case PGlassStyle.tinted:
        base = (tint ?? p.primary).withValues(alpha: 0.88);
        sheen = 0.28;
    }

    final decoration = BoxDecoration(
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: radius,
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.alphaBlend(Colors.white.withValues(alpha: sheen), base),
          base,
          base,
        ],
        stops: const [0, 0.55, 1],
      ),
    );

    Widget surface = DecoratedBox(
      decoration: decoration,
      child: CustomPaint(
        foregroundPainter: _RimPainter(
          radius: radius,
          circle: circle,
          light: style == PGlassStyle.tinted
              ? Colors.white.withValues(alpha: 0.55)
              : p.glassRimLight,
          shade: p.glassRimShade,
        ),
        child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
      ),
    );

    if (blurSigma > 0) {
      surface = BackdropFilter(
        filter: ui.ImageFilter.compose(
          outer: ui.ImageFilter.blur(
            sigmaX: blurSigma,
            sigmaY: blurSigma,
            tileMode: TileMode.mirror,
          ),
          inner: _saturate,
        ),
        child: surface,
      );
    }

    surface = circle
        ? ClipOval(child: surface)
        : ClipRRect(borderRadius: radius!, child: surface);

    return Container(
      width: width,
      height: height,
      decoration: shadow
          ? BoxDecoration(
              shape: circle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: radius,
              boxShadow: [
                BoxShadow(
                  color: p.glassShadow,
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                  spreadRadius: -4,
                ),
                BoxShadow(
                  color: p.glassShadow.withValues(alpha: p.glassShadow.a * 0.5),
                  blurRadius: 3,
                  offset: const Offset(0, 1),
                ),
              ],
            )
          : null,
      child: surface,
    );
  }
}

/// 빛을 받는 좌상단이 밝고, 우하단에 옅은 그늘이 지는 1px 테두리
class _RimPainter extends CustomPainter {
  _RimPainter({
    required this.radius,
    required this.circle,
    required this.light,
    required this.shade,
  });

  final BorderRadius? radius;
  final bool circle;
  final Color light;
  final Color shade;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = circle
        ? RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide / 2))
        : radius!.toRRect(rect);
    final inner = rrect.deflate(0.5);

    final highlight = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          light,
          light.withValues(alpha: 0),
          light.withValues(alpha: 0),
          light.withValues(alpha: light.a * 0.6),
        ],
        stops: const [0, 0.38, 0.7, 1],
      ).createShader(rect);
    canvas.drawRRect(inner, highlight);

    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = shade.withValues(alpha: shade.a * 0.6);
    canvas.drawRRect(rrect.deflate(0.3), edge);
  }

  @override
  bool shouldRepaint(_RimPainter old) =>
      old.light != light ||
      old.shade != shade ||
      old.radius != radius ||
      old.circle != circle;
}

/// 눌렀을 때 유리처럼 살짝 눌렸다가 탄성 있게 돌아오는 인터랙션 + 햅틱
class PPressable extends StatefulWidget {
  const PPressable({
    super.key,
    this.child,
    required this.onTap,
    this.builder,
    this.pressedScale = 0.95,
    this.haptic = true,
    this.semanticLabel,
    this.selected,
  });

  final Widget? child;

  /// 눌림 상태에 따라 모양이 바뀌는 자식 (플랫 버튼이 엣지 위로 눌리는 표현 등)
  final Widget Function(bool pressed)? builder;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool haptic;
  final String? semanticLabel;
  final bool? selected;

  @override
  State<PPressable> createState() => _PPressableState();
}

class _PPressableState extends State<PPressable> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.selected,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        onTap: enabled
            ? () {
                if (widget.haptic) HapticFeedback.selectionClick();
                widget.onTap!();
              }
            : null,
        child: AnimatedScale(
          scale: _down ? widget.pressedScale : 1,
          duration: _down ? PMotion.fast : PMotion.slow,
          curve: _down ? Curves.easeOut : PMotion.emphasized,
          child: widget.builder?.call(_down) ?? widget.child,
        ),
      ),
    );
  }
}

/// 둥근 유리 아이콘 버튼 (내비게이션 바 뒤로가기/더보기 등)
class PGlassIconButton extends StatelessWidget {
  const PGlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 44,
    this.tooltip,
    this.tinted = false,
    this.iconColor,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final String? tooltip;
  final bool tinted;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return PPressable(
      onTap: onTap,
      semanticLabel: tooltip,
      pressedScale: 0.9,
      child: PGlass(
        circle: true,
        width: size,
        height: size,
        style: tinted ? PGlassStyle.tinted : PGlassStyle.regular,
        child: Center(
          child: Icon(
            icon,
            size: size * 0.48,
            color: iconColor ?? (tinted ? p.onPrimary : p.fg),
          ),
        ),
      ),
    );
  }
}
