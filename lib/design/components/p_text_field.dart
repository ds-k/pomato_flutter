import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tokens.dart';

/// SEED TextField 스타일: 라벨 + 테두리 박스 + 설명/에러 + 글자수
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
    this.autofocus = false,
    this.textInputAction,
    this.enabled = true,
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
  final bool autofocus;
  final TextInputAction? textInputAction;
  final bool enabled;

  @override
  State<PTextField> createState() => _PTextFieldState();
}

class _PTextFieldState extends State<PTextField> {
  final _focus = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() => _focused = _focus.hasFocus));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasError = widget.errorText != null;
    final borderColor = hasError
        ? PColors.danger
        : _focused
            ? PColors.fgNeutral
            : PColors.strokeStrong;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: PTypo.label2),
          const SizedBox(height: 8),
        ],
        AnimatedContainer(
          duration: PMotion.fast,
          decoration: BoxDecoration(
            color: widget.enabled ? PColors.bgLayerDefault : PColors.bgLayerFill,
            borderRadius: BorderRadius.circular(PRadius.r8),
            border: Border.all(color: borderColor, width: _focused || hasError ? 1.5 : 1),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            crossAxisAlignment: (widget.maxLines ?? 2) > 1
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  enabled: widget.enabled,
                  autofocus: widget.autofocus,
                  maxLines: widget.maxLines,
                  minLines: widget.minLines,
                  maxLength: widget.maxLength,
                  keyboardType: widget.keyboardType,
                  inputFormatters: widget.inputFormatters,
                  textInputAction: widget.textInputAction,
                  onChanged: widget.onChanged,
                  style: PTypo.body1,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    counterText: '',
                    hintText: widget.hint,
                    hintStyle: PTypo.body1.copyWith(color: PColors.fgPlaceholder),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              if (widget.suffixText != null)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 14, bottom: 14),
                  child: Text(widget.suffixText!, style: PTypo.body1),
                ),
            ],
          ),
        ),
        if (hasError || widget.description != null || widget.maxLength != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.errorText ?? widget.description ?? '',
                    style: PTypo.caption1.copyWith(
                      color: hasError ? PColors.danger : PColors.fgNeutralMuted,
                    ),
                  ),
                ),
                if (widget.maxLength != null && widget.controller != null)
                  ValueListenableBuilder(
                    valueListenable: widget.controller!,
                    builder: (_, v, __) => Text(
                      '${v.text.characters.length}/${widget.maxLength}',
                      style: PTypo.caption1,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// 천 단위 콤마 포맷터 (금액 입력용)
class ThousandsFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final number = int.parse(digits.length > 12 ? digits.substring(0, 12) : digits);
    final text = number.toString().replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (_) => ',',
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
