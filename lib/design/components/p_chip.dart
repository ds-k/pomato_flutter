import 'package:flutter/material.dart';
import '../tokens.dart';

/// 필터/선택 칩 (SEED ChipFilter 스타일: 선택 시 진한 회색 채움)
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: PMotion.fast,
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: selected ? PScale.gray900 : PColors.bgLayerDefault,
          borderRadius: BorderRadius.circular(PRadius.full),
          border: Border.all(color: selected ? PScale.gray900 : PColors.strokeNeutral),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: selected ? Colors.white : PColors.fgNeutral),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: PTypo.label3.copyWith(
                color: selected ? Colors.white : PColors.fgNeutral,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum PBadgeTone { brand, neutral, success, info, danger, warning }

/// 작은 상태 뱃지 (모집중/진행중 등)
class PBadge extends StatelessWidget {
  const PBadge(this.label, {super.key, this.tone = PBadgeTone.neutral, this.solid = false});

  final String label;
  final PBadgeTone tone;
  final bool solid;

  ({Color bg, Color fg}) get _c {
    switch (tone) {
      case PBadgeTone.brand:
        return (bg: PColors.primaryLow, fg: PColors.fgBrand);
      case PBadgeTone.neutral:
        return (bg: PColors.bgLayerFill, fg: PColors.fgNeutralSubtle);
      case PBadgeTone.success:
        return (bg: PColors.successLow, fg: PColors.success);
      case PBadgeTone.info:
        return (bg: PColors.infoLow, fg: PColors.info);
      case PBadgeTone.danger:
        return (bg: PColors.dangerLow, fg: PColors.danger);
      case PBadgeTone.warning:
        return (bg: PColors.warningLow, fg: const Color(0xFFB87A00));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: solid ? c.fg : c.bg,
        borderRadius: BorderRadius.circular(PRadius.r4),
      ),
      child: Text(
        label,
        style: PTypo.caption2.copyWith(
          fontWeight: FontWeight.w700,
          color: solid ? Colors.white : c.fg,
          height: 1.2,
        ),
      ),
    );
  }
}

/// 스킬/키워드 태그
class PTag extends StatelessWidget {
  const PTag(this.label, {super.key, this.onDelete});

  final String label;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(10, 6, onDelete == null ? 10 : 6, 6),
      decoration: BoxDecoration(
        color: PColors.bgLayerFill,
        borderRadius: BorderRadius.circular(PRadius.r6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: PTypo.label3.copyWith(color: PColors.fgNeutralSubtle)),
          if (onDelete != null) ...[
            const SizedBox(width: 2),
            GestureDetector(
              onTap: onDelete,
              child: const Icon(Icons.close_rounded, size: 16, color: PColors.fgNeutralMuted),
            ),
          ],
        ],
      ),
    );
  }
}
