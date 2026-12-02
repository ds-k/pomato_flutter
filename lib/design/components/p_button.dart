import 'package:flutter/material.dart';
import '../tokens.dart';

enum PButtonVariant {
  /// 오렌지 채움 — 화면의 핵심 액션
  primary,

  /// 연한 오렌지 — 보조 강조
  primaryLow,

  /// 회색 채움 — 일반 보조 액션
  secondary,

  /// 테두리
  outline,

  /// 위험 액션
  danger,

  /// 배경 없는 텍스트 버튼
  ghost,
}

enum PButtonSize { large, medium, small }

class PButton extends StatefulWidget {
  const PButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PButtonVariant.primary,
    this.size = PButtonSize.large,
    this.loading = false,
    this.expand = true,
    this.leading,
  });

  final String label;
  final VoidCallback? onPressed;
  final PButtonVariant variant;
  final PButtonSize size;
  final bool loading;
  final bool expand;
  final Widget? leading;

  @override
  State<PButton> createState() => _PButtonState();
}

class _PButtonState extends State<PButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.loading;

  ({Color bg, Color bgPressed, Color fg, Color? border}) get _colors {
    switch (widget.variant) {
      case PButtonVariant.primary:
        return (bg: PColors.primary, bgPressed: PColors.primaryPressed, fg: PColors.onPrimary, border: null);
      case PButtonVariant.primaryLow:
        return (bg: PColors.primaryLow, bgPressed: PColors.primaryLowPressed, fg: PColors.fgBrand, border: null);
      case PButtonVariant.secondary:
        return (bg: PColors.bgLayerFill, bgPressed: PScale.gray200, fg: PColors.fgNeutral, border: null);
      case PButtonVariant.outline:
        return (bg: PColors.bgLayerDefault, bgPressed: PColors.bgLayerFill, fg: PColors.fgNeutral, border: PColors.strokeStrong);
      case PButtonVariant.danger:
        return (bg: PColors.danger, bgPressed: const Color(0xFFD42A1E), fg: Colors.white, border: null);
      case PButtonVariant.ghost:
        return (bg: Colors.transparent, bgPressed: PColors.bgLayerFill, fg: PColors.fgNeutralSubtle, border: null);
    }
  }

  ({double height, double padding, TextStyle text}) get _metrics {
    switch (widget.size) {
      case PButtonSize.large:
        return (height: 52, padding: 20, text: PTypo.label1.copyWith(fontWeight: FontWeight.w700));
      case PButtonSize.medium:
        return (height: 40, padding: 16, text: PTypo.label2);
      case PButtonSize.small:
        return (height: 32, padding: 12, text: PTypo.label3);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _colors;
    final m = _metrics;
    final disabled = !_enabled && !widget.loading;
    final bg = disabled
        ? (widget.variant == PButtonVariant.ghost ? Colors.transparent : PColors.bgDisabled)
        : (_pressed ? c.bgPressed : c.bg);
    final fg = disabled ? PColors.fgDisabled : c.fg;

    final child = widget.loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.2, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.leading != null) ...[
                IconTheme(data: IconThemeData(color: fg, size: 18), child: widget.leading!),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  style: m.text.copyWith(color: fg),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
        onTap: _enabled ? widget.onPressed : null,
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1,
          duration: PMotion.fast,
          child: AnimatedContainer(
            duration: PMotion.fast,
            height: m.height,
            width: widget.expand ? double.infinity : null,
            padding: EdgeInsets.symmetric(horizontal: m.padding),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(
                widget.size == PButtonSize.large ? PRadius.r8 : PRadius.r6,
              ),
              border: c.border == null ? null : Border.all(color: c.border!),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// 화면 하단 고정 CTA 영역 (SafeArea + 상단 구분선)
class PBottomBar extends StatelessWidget {
  const PBottomBar({super.key, required this.child, this.divider = true});

  final Widget child;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: PColors.bgLayerDefault,
        border: divider
            ? const Border(top: BorderSide(color: PColors.strokeDivider))
            : null,
      ),
      padding: const EdgeInsets.fromLTRB(PSpace.gutter, 12, PSpace.gutter, 12),
      child: SafeArea(top: false, child: child),
    );
  }
}

/// 당근 '글쓰기' 스타일의 확장형 플로팅 버튼
class PFab extends StatelessWidget {
  const PFab({super.key, required this.label, required this.onPressed, this.icon = Icons.add});

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PColors.primary,
      shape: const StadiumBorder(),
      elevation: 4,
      shadowColor: PScale.orange500.withValues(alpha: 0.4),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 22),
              const SizedBox(width: 4),
              Text(label, style: PTypo.label1.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }
}
