import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../data/models/category.dart';
import '../../data/models/project.dart';
import '../../design/design.dart';

/// 카테고리 썸네일 (당근 목록의 좌측 이미지 자리)
class CategoryThumb extends StatelessWidget {
  const CategoryThumb(this.category, {super.key, this.size = 72});

  final ProjectCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: category.bg,
        borderRadius: BorderRadius.circular(size >= 64 ? PRadius.r12 : PRadius.r8),
      ),
      child: Icon(category.icon, color: category.fg, size: size * 0.42),
    );
  }
}

/// 홈 피드 / 내 작업 목록 공통 아이템
class ProjectListTile extends StatelessWidget {
  const ProjectListTile({super.key, required this.project, required this.onTap, this.showStatus = false});

  final ProjectItem project;
  final VoidCallback onTap;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final p = project;
    final dday = p.status == ProjectStatus.open ? dDay(p.deadline) : null;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: PSpace.gutter, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CategoryThumb(p.category, size: 96),
            const SizedBox(width: 14),
            Expanded(
              child: SizedBox(
                height: 96,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.title,
                      style: PTypo.body1.copyWith(height: 1.35),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${p.category.label} · ${timeAgo(p.createdAt)}',
                      style: PTypo.caption1,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        if (showStatus || p.status != ProjectStatus.open) ...[
                          PBadge(p.status.label, tone: p.status.tone),
                          const SizedBox(width: 6),
                        ],
                        Text(formatWon(p.budget), style: PTypo.subtitle2),
                        if (p.negotiable) ...[
                          const SizedBox(width: 4),
                          Text('협의가능', style: PTypo.caption2.copyWith(color: PColors.fgBrand, fontWeight: FontWeight.w600)),
                        ],
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        if (dday != null) PBadge(dday, tone: dday == 'D-Day' ? PBadgeTone.danger : PBadgeTone.neutral),
                        const Spacer(),
                        _Counter(icon: Icons.person_outline_rounded, count: p.proposalCount),
                        _Counter(icon: Icons.chat_bubble_outline_rounded, count: p.chatCount),
                        _Counter(
                          icon: p.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          count: p.likeCount,
                          color: p.isLiked ? PColors.primary : null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.icon, required this.count, this.color});

  final IconData icon;
  final int count;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Row(
        children: [
          Icon(icon, size: 15, color: color ?? PColors.fgNeutralMuted),
          const SizedBox(width: 2),
          Text('$count', style: PTypo.caption1),
        ],
      ),
    );
  }
}

class ListDivider extends StatelessWidget {
  const ListDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, indent: PSpace.gutter, endIndent: PSpace.gutter);
}
