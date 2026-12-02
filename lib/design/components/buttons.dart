import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../tokens.dart';

enum PButtonVariant {
  /// 오렌지 플랫 + 엣지 — 화면의 핵심 액션
  primary,

  /// 반투명 유리 — 내비게이션 계층 위의 보조 액션
  glass,

  /// 연한 오렌지 채움
  tinted,

  /// 회색 채움
  secondary,

  /// 흰 바탕 + 테두리 + 엣지 (랜딩의 보조 버튼)
  outline,

  /// 배경 없는 텍스트 버튼
  plain,

  /// 파괴적 액션
  destructive,
}

enum PButtonSize { large, medium, small }

/// 캡슐형 버튼 (iOS 26)
class PButton extends StatelessWidget {
  const PButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PButtonVariant.primary,
    this.size = PButtonSize.large,
    this.loading = false,
    this.expand = true,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final PButtonVariant variant;
  final PButtonSize size;
  final bool loading;
  final bool expand;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final enabled = onPressed != null && !loading;
    final (height, hPad, text) = switch (size) {
      PButtonSize.large => (54.0, 24.0, PTypo.headline),
      PButtonSize.medium => (
        44.0,
        18.0,
        PTypo.callout.copyWith(fontWeight: FontWeight.w600),
      ),
      PButtonSize.small => (34.0, 14.0, PTypo.subheadStrong),
    };

    final Color fg = !enabled && !loading
        ? p.fgTertiary
        : switch (variant) {
            PButtonVariant.primary => p.onPrimary,
            PButtonVariant.destructive => Colors.white,
            PButtonVariant.tinted => p.fgBrand,
            PButtonVariant.plain => p.fgBrand,
            _ => p.fg,
          };

    final content = SizedBox(
      height: height,
      width: expand ? double.infinity : null,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: hPad),
        child: Center(
          widthFactor: 1,
          child: loading
              ? CupertinoActivityIndicator(color: fg, radius: 9)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: text.fontSize! + 3, color: fg),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: text.c(fg),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );

    Widget flat(Color fill, bool pressed) {
      // 눌리면 엣지 위로 내려앉는다
      final d = pressed ? 1.0 : PEdge.depth;
      return AnimatedContainer(
        duration: PMotion.fast,
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, PEdge.depth - d, 0),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(PRadius.full),
          boxShadow: PEdge.shadow(PEdge.of(fill), depth: d),
        ),
        child: content,
      );
    }

    Widget surface(bool pressed) {
      if (!enabled && !loading) {
        return DecoratedBox(
          decoration: BoxDecoration(
            color: p.fill,
            borderRadius: BorderRadius.circular(PRadius.full),
          ),
          child: content,
        );
      }
      return switch (variant) {
        PButtonVariant.primary => flat(p.primary, pressed),
        PButtonVariant.destructive => flat(p.danger, pressed),
        PButtonVariant.glass => PGlass(child: content),
        PButtonVariant.tinted => DecoratedBox(
          decoration: BoxDecoration(
            color: p.primarySoft,
            borderRadius: BorderRadius.circular(PRadius.full),
          ),
          child: content,
        ),
        PButtonVariant.secondary => DecoratedBox(
          decoration: BoxDecoration(
            color: p.fill,
            borderRadius: BorderRadius.circular(PRadius.full),
          ),
          child: content,
        ),
        PButtonVariant.outline => AnimatedContainer(
          duration: PMotion.fast,
          transform: Matrix4.translationValues(
            0,
            pressed ? PEdge.depth - 1 : 0,
            0,
          ),
          decoration: BoxDecoration(
            color: p.bgElevated,
            borderRadius: BorderRadius.circular(PRadius.full),
            border: Border.all(color: p.separator, width: 1.2),
            boxShadow: PEdge.shadow(
              PEdge.neutral(p),
              depth: pressed ? 1 : PEdge.depth,
            ),
          ),
          child: content,
        ),
        PButtonVariant.plain => content,
      };
    }

    final hasEdge =
        variant == PButtonVariant.primary ||
        variant == PButtonVariant.destructive ||
        variant == PButtonVariant.outline;
    return Padding(
      // 엣지 두께만큼 아래 공간을 확보해 레이아웃이 흔들리지 않게
      padding: EdgeInsets.only(
        bottom: hasEdge && (enabled || loading) ? PEdge.depth : 0,
      ),
      child: PPressable(
        onTap: enabled ? onPressed : null,
        semanticLabel: label,
        pressedScale: hasEdge ? 1 : (size == PButtonSize.large ? 0.97 : 0.94),
        builder: surface,
      ),
    );
  }
}
