import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../mascot.dart';
import '../tokens.dart';
import 'buttons.dart';

enum PBadgeTone { brand, neutral, success, info, danger, warning }

/// 상태 뱃지 (캡슐)
class PBadge extends StatelessWidget {
  const PBadge(this.label, {super.key, this.tone = PBadgeTone.neutral});

  final String label;
  final PBadgeTone tone;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final color = switch (tone) {
      PBadgeTone.brand => p.fgBrand,
      PBadgeTone.neutral => p.fgSecondary,
      PBadgeTone.success => p.success,
      PBadgeTone.info => p.info,
      PBadgeTone.danger => p.danger,
      PBadgeTone.warning => p.isDark ? p.warning : const Color(0xFFB87A00),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: tone == PBadgeTone.neutral
            ? p.fill
            : color.withValues(alpha: p.isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(PRadius.full),
      ),
      child: Text(
        label,
        style: PTypo.caption2.copyWith(color: color, height: 1.25),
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
    final p = context.p;
    return Container(
      padding: EdgeInsets.fromLTRB(12, 6, onDelete == null ? 12 : 6, 6),
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(PRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: PTypo.footnote.copyWith(
              color: p.fg,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (onDelete != null) ...[
            const SizedBox(width: 2),
            Semantics(
              button: true,
              label: '$label 삭제',
              child: GestureDetector(
                onTap: onDelete,
                child: Icon(
                  Icons.cancel_rounded,
                  size: 18,
                  color: p.fgTertiary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// 프로필 아바타. 이미지가 없으면 닉네임 기반 그라데이션 + 이니셜
class PAvatar extends StatelessWidget {
  const PAvatar({super.key, this.imageUrl, this.name, this.size = 40});

  final String? imageUrl;
  final String? name;
  final double size;

  static const _colors = [
    PScale.orange500,
    Color(0xFF1FA463),
    PScale.blue,
    PScale.indigo,
    Color(0xFFF0457A),
    Color(0xFF1593B0),
  ];

  @override
  Widget build(BuildContext context) {
    final n = (name ?? '').trim();
    final idx = n.isEmpty
        ? 0
        : n.codeUnits.fold<int>(0, (a, b) => a + b) % _colors.length;
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: _colors[idx]),
      child: Text(
        n.isEmpty ? '?' : n.characters.first,
        style: PTypo.headline.copyWith(
          color: Colors.white,
          fontSize: size * 0.42,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    final url = imageUrl;
    if (url == null || !url.startsWith('http')) return fallback;
    return ClipOval(
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}

class PRating extends StatelessWidget {
  const PRating({super.key, required this.value, this.size = 14, this.count});

  final double? value;
  final double size;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size + 3, color: PScale.yellow),
        const SizedBox(width: 2),
        Text(
          value == null ? '-' : value!.toStringAsFixed(1),
          style: PTypo.subheadStrong.copyWith(fontSize: size, color: p.fg),
        ),
        if (count != null)
          Text(
            ' ($count)',
            style: PTypo.footnote.copyWith(
              fontSize: size - 1,
              color: p.fgSecondary,
            ),
          ),
      ],
    );
  }
}

class PLoading extends StatelessWidget {
  const PLoading({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: PMascotLoader());
}

/// 빈 화면/에러 상태 — 포마토가 상황에 맞는 표정으로 안내하고,
/// 옆의 플랫 배지 아이콘이 무엇에 대한 화면인지 알려준다.
class PEmptyState extends StatelessWidget {
  const PEmptyState({
    super.key,
    required this.title,
    this.description,
    this.icon = Icons.inbox_outlined,
    this.mood = PomatoMood.happy,
    this.pose,
    this.action,
  });

  final String title;
  final String? description;
  final IconData icon;
  final PomatoMood mood;

  /// 지정하지 않으면 표정에 맞춰 손 흔들기/가만히
  final PomatoPose? pose;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final resting = pose == PomatoPose.rest;
    final p = context.p;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 56),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: resting ? 150 : 120,
              height: resting ? 82 : 104,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: resting ? 15 : 12,
                    top: resting ? -44 : 0,
                    child: PMascot(
                      size: resting ? 120 : 96,
                      mood: mood,
                      pose:
                          pose ??
                          (mood == PomatoMood.sad || mood == PomatoMood.sleepy
                              ? PomatoPose.idle
                              : PomatoPose.wave),
                      animate: true,
                    ),
                  ),
                  // 쉬는 포즈는 몸이 옆으로 퍼지므로 배지를 생략
                  if (!resting)
                    Positioned(
                      right: 0,
                      bottom: 4,
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: p.bgElevated,
                          shape: BoxShape.circle,
                          border: Border.all(color: p.separator),
                          boxShadow: PEdge.shadow(PEdge.neutral(p), depth: 2),
                        ),
                        child: Icon(icon, size: 19, color: p.fg),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: PTypo.title3.c(p.fg),
              textAlign: TextAlign.center,
            ),
            if (description != null) ...[
              const SizedBox(height: 6),
              Text(
                description!,
                style: PTypo.subhead.c(p.fgSecondary),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: 22), action!],
          ],
        ),
      ),
    );
  }
}

/// iOS inset-grouped 카드
class PCard extends StatelessWidget {
  const PCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.onTap,
    this.highlight,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? highlight;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final card = Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: p.bgElevated,
        borderRadius: BorderRadius.circular(PRadius.lg),
        border: highlight != null
            ? Border.all(color: highlight!, width: 1.5)
            : null,
      ),
      child: child,
    );
    if (onTap == null) return card;
    return PPressable(
      onTap: onTap,
      pressedScale: 0.98,
      haptic: false,
      child: card,
    );
  }
}

/// 섹션 제목 (grouped list header)
class PSectionHeader extends StatelessWidget {
  const PSectionHeader(
    this.title, {
    super.key,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(20, 24, 20, 8),
  });

  final String title;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Padding(
      padding: padding,
      child: Row(
        children: [
          Expanded(child: Text(title, style: PTypo.title3.c(p.fg))),
          ?trailing,
        ],
      ),
    );
  }
}

/// 그룹 리스트의 한 줄
class PListRow extends StatelessWidget {
  const PListRow({
    super.key,
    required this.title,
    this.icon,
    this.iconColor,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.value,
  });

  final String title;
  final IconData? icon;
  final Color? iconColor;
  final Widget? trailing;
  final String? value;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final color = destructive ? p.danger : p.fg;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            if (icon != null) ...[
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: (iconColor ?? (destructive ? p.danger : p.primary)),
                  borderRadius: BorderRadius.circular(PRadius.xs),
                ),
                child: Icon(icon, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(title, style: PTypo.body.c(color))),
            if (value != null) Text(value!, style: PTypo.body.c(p.fgSecondary)),
            trailing ??
                (onTap != null && !destructive
                    ? Icon(Icons.chevron_right_rounded, color: p.fgTertiary)
                    : const SizedBox.shrink()),
          ],
        ),
      ),
    );
  }
}

/// 여러 줄을 하나의 둥근 카드로 묶고 사이에 inset 구분선을 넣는다
class PListGroup extends StatelessWidget {
  const PListGroup({
    super.key,
    required this.children,
    this.margin = const EdgeInsets.symmetric(horizontal: PSpace.gutter),
  });

  final List<Widget> children;
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Container(
      margin: margin,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: p.bgElevated,
        borderRadius: BorderRadius.circular(PRadius.lg),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 0.5,
                  thickness: 0.5,
                  indent: 58,
                  color: p.separator,
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

class PInfoRow extends StatelessWidget {
  const PInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.strong = false,
  });

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 64,
            child: Text(label, style: PTypo.subhead.c(p.fgSecondary)),
          ),
          Expanded(
            child: Text(
              value,
              style: (strong ? PTypo.subheadStrong : PTypo.subhead).c(p.fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// 리스트 아이템 사이 구분선
class PDivider extends StatelessWidget {
  const PDivider({super.key, this.indent = PSpace.gutter});
  final double indent;

  @override
  Widget build(BuildContext context) => Divider(
    height: 0.5,
    thickness: 0.5,
    indent: indent,
    endIndent: PSpace.gutter,
    color: context.p.separator,
  );
}

/// 에러 + 다시 시도
class PErrorState extends StatelessWidget {
  const PErrorState({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return PEmptyState(
      icon: Icons.wifi_off_rounded,
      mood: PomatoMood.sad,
      title: '불러오지 못했어요',
      description: error.toString(),
      action: PButton(
        label: '다시 시도',
        variant: PButtonVariant.secondary,
        size: PButtonSize.medium,
        expand: false,
        onPressed: onRetry,
      ),
    );
  }
}
