import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../tokens.dart';

/// iOS 스타일 채움형 입력 필드 (라벨 + 필드 + 설명/에러 + 글자수)
class PTextField extends StatefulWidget {
  const PTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.description,
    this.errorText,
    this.maxLength,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.inputFormatters,
    this.suffixText,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
    this.textInputAction,
    this.prefixIcon,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? description;
  final String? errorText;
  final int? maxLength;
  final int? maxLines;
  final int? minLines;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? suffixText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final IconData? prefixIcon;

  @override
  State<PTextField> createState() => _PTextFieldState();
}

class _PTextFieldState extends State<PTextField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final hasError = widget.errorText != null;
    final focused = _focus.hasFocus;
    final multiline = (widget.maxLines ?? 2) > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null)
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              widget.label!,
              style: PTypo.subheadStrong.c(p.fgSecondary),
            ),
          ),
        AnimatedContainer(
          duration: PMotion.fast,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: focused ? p.bgElevated : p.fill,
            borderRadius: BorderRadius.circular(PRadius.md),
            border: Border.all(
              color: hasError
                  ? p.danger
                  : (focused ? p.primary : Colors.transparent),
              width: 1.5,
            ),
            boxShadow: focused
                ? [
                    BoxShadow(
                      color: (hasError ? p.danger : p.primary).withValues(
                        alpha: 0.15,
                      ),
                      blurRadius: 0,
                      spreadRadius: 4,
                    ),
                  ]
                : null,
          ),
          child: Row(
            crossAxisAlignment: multiline
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              if (widget.prefixIcon != null) ...[
                Icon(widget.prefixIcon, size: 20, color: p.fgSecondary),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  autofocus: widget.autofocus,
                  maxLines: widget.maxLines,
                  minLines: widget.minLines,
                  maxLength: widget.maxLength,
                  keyboardType: widget.keyboardType,
                  inputFormatters: widget.inputFormatters,
                  textInputAction: widget.textInputAction,
                  onChanged: widget.onChanged,
                  onSubmitted: widget.onSubmitted,
                  style: PTypo.body.c(p.fg),
                  cursorColor: p.primary,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    counterText: '',
                    hintText: widget.hint,
                    hintStyle: PTypo.body.c(p.fgPlaceholder),
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
              if (widget.suffixText != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 15, bottom: 15),
                  child: Text(
                    widget.suffixText!,
                    style: PTypo.bodyStrong.c(p.fgSecondary),
                  ),
                ),
            ],
          ),
        ),
        if (hasError || widget.description != null || widget.maxLength != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.errorText ?? widget.description ?? '',
                    style: PTypo.footnote.c(
                      hasError ? p.danger : p.fgSecondary,
                    ),
                  ),
                ),
                if (widget.maxLength != null && widget.controller != null)
                  ValueListenableBuilder(
                    valueListenable: widget.controller!,
                    builder: (_, v, _) => Text(
                      '${v.text.characters.length}/${widget.maxLength}',
                      style: PTypo.footnote.c(p.fgTertiary),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// 필터 칩 (캡슐). 선택 시 오렌지 플랫 + 엣지.
class PChip extends StatelessWidget {
  const PChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final fg = selected ? p.onPrimary : p.fg;
    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: SizedBox(
        height: 36,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 5),
            ],
            Text(label, style: PTypo.subheadStrong.c(fg)),
          ],
        ),
      ),
    );
    return PPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: label,
      pressedScale: 0.92,
      child: AnimatedSwitcher(
        duration: PMotion.fast,
        child: selected
            ? DecoratedBox(
                key: const ValueKey(1),
                decoration: BoxDecoration(
                  color: p.primary,
                  borderRadius: BorderRadius.circular(PRadius.full),
                  boxShadow: PEdge.shadow(PEdge.of(p.primary), depth: 2),
                ),
                child: body,
              )
            : DecoratedBox(
                key: const ValueKey(0),
                decoration: BoxDecoration(
                  color: p.fill,
                  borderRadius: BorderRadius.circular(PRadius.full),
                ),
                child: body,
              ),
      ),
    );
  }
}

/// 세그먼트 컨트롤 — 회색 트랙 위로 플랫한 선택 알약이 미끄러진다
class PSegmented extends StatelessWidget {
  const PSegmented({
    super.key,
    required this.segments,
    required this.index,
    required this.onChanged,
  });

  final List<String> segments;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Container(
      height: 40,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(PRadius.full),
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth / segments.length;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: PMotion.normal,
                curve: PMotion.emphasized,
                left: w * index,
                top: 0,
                bottom: 0,
                width: w,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: p.isDark ? const Color(0xFF3A3A3C) : Colors.white,
                    borderRadius: BorderRadius.circular(PRadius.full),
                    boxShadow: PEdge.shadow(PEdge.neutral(p), depth: 2),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < segments.length; i++)
                    Expanded(
                      child: PPressable(
                        onTap: () => onChanged(i),
                        selected: i == index,
                        semanticLabel: segments[i],
                        pressedScale: 0.96,
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: PMotion.fast,
                            style: PTypo.subheadStrong.c(
                              i == index ? p.fg : p.fgSecondary,
                            ),
                            child: Text(segments[i]),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 체크박스 (원형, iOS 스타일)
class PCheck extends StatelessWidget {
  const PCheck({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return PPressable(
      onTap: () => onChanged(!value),
      selected: value,
      semanticLabel: label,
      pressedScale: 0.97,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: PMotion.fast,
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? p.primary : Colors.transparent,
              border: Border.all(
                color: value ? p.primary : p.fgTertiary,
                width: 1.6,
              ),
            ),
            child: value
                ? Icon(Icons.check_rounded, size: 16, color: p.onPrimary)
                : null,
          ),
          const SizedBox(width: 8),
          Text(label, style: PTypo.subhead.c(p.fg)),
        ],
      ),
    );
  }
}

/// 천 단위 콤마 포맷터 (금액 입력)
class ThousandsFormatter extends TextInputFormatter {
  static String format(int value) => value.toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final text = format(
      int.parse(digits.length > 12 ? digits.substring(0, 12) : digits),
    );
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

int? parseWon(String text) {
  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  return digits.isEmpty ? null : int.parse(digits);
}
