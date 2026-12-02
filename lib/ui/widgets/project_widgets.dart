import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../data/models/category.dart';
import '../../data/models/project.dart';
import '../../design/design.dart';

/// 분야 썸네일: 단색 + 흰 아이콘 + 한 톤 어두운 단색 코너(플랫한 엣지)
class CategoryThumb extends StatelessWidget {
  const CategoryThumb(this.category, {super.key, this.size = 72});

  final ProjectCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.28);
    return ClipRRect(
      borderRadius: radius,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            Positioned.fill(child: ColoredBox(color: category.color)),
            // 오른쪽 아래에 걸친 큰 원 — 그라데이션 대신 단색 면 분할로 깊이를 준다
            Positioned(
              right: -size * 0.35,
              bottom: -size * 0.45,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: PEdge.of(category.color, amount: 0.12),
                ),
              ),
            ),
            Center(
              child: Icon(
                category.icon,
                color: Colors.white,
                size: size * 0.44,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 홈 피드 / 내 작업 목록 공통 아이템
class ProjectListTile extends StatelessWidget {
  const ProjectListTile({
    super.key,
    required this.project,
    required this.onTap,
    this.showStatus = false,
  });

  final ProjectItem project;
  final VoidCallback onTap;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final pr = project;
    final dday = pr.status == ProjectStatus.open ? dDay(pr.deadline) : null;
    return PPressable(
      onTap: onTap,
      haptic: false,
      pressedScale: 0.98,
      semanticLabel: '${pr.title}, ${formatWon(pr.budget)}',
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PSpace.gutter,
          vertical: 14,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CategoryThumb(pr.category, size: 92),
            const SizedBox(width: 14),
            Expanded(
              child: SizedBox(
                height: 92,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pr.title,
                      style: PTypo.bodyStrong.copyWith(
                        color: p.fg,
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${pr.category.label} · ${timeAgo(pr.createdAt)}',
                      style: PTypo.footnote.c(p.fgSecondary),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        if (showStatus || pr.status != ProjectStatus.open) ...[
                          PBadge(pr.status.label, tone: pr.status.tone),
                          const SizedBox(width: 6),
                        ],
                        Text(
                          formatWon(pr.budget),
                          style: PTypo.headline.c(p.fg),
                        ),
                        if (pr.negotiable) ...[
                          const SizedBox(width: 5),
                          Text('협의', style: PTypo.caption.c(p.fgBrand)),
                        ],
                        const Spacer(),
                        if (dday != null)
                          PBadge(
                            dday,
                            tone: dday == 'D-Day'
                                ? PBadgeTone.danger
                                : PBadgeTone.neutral,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _Counter(
                          icon: Icons.person_rounded,
                          count: pr.proposalCount,
                          label: '지원',
                        ),
                        _Counter(
                          icon: Icons.chat_bubble_rounded,
                          count: pr.chatCount,
                          label: '채팅',
                        ),
                        _Counter(
                          icon: pr.isLiked
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          count: pr.likeCount,
                          label: '관심',
                          color: pr.isLiked ? p.primary : null,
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
  const _Counter({
    required this.icon,
    required this.count,
    required this.label,
    this.color,
  });

  final IconData icon;
  final int count;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    final p = context.p;
    return Semantics(
      label: '$label $count',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(right: 10),
        child: Row(
          children: [
            Icon(icon, size: 13, color: color ?? p.fgTertiary),
            const SizedBox(width: 3),
            Text('$count', style: PTypo.caption.c(p.fgSecondary)),
          ],
        ),
      ),
    );
  }
}
