import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../data/models/project.dart';
import '../../../design/design.dart';
import '../../providers/providers.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../chat/chat_room_page.dart';
import '../profile/user_profile_page.dart';

/// 의뢰인이 받은 지원서 목록
class ProposalsPage extends ConsumerWidget {
  const ProposalsPage({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.p;
    final async = ref.watch(projectProposalsProvider(projectId));
    final open =
        ref.watch(projectDetailProvider(projectId)).value?.status ==
        ProjectStatus.open;

    return PScaffold(
      title: '지원자',
      largeTitle: true,
      background: p.bgGrouped,
      body: async.when(
        loading: () => const PLoading(),
        error: (e, _) => PErrorState(
          error: e,
          onRetry: () => ref.invalidate(projectProposalsProvider(projectId)),
        ),
        data: (list) => RefreshIndicator.adaptive(
          onRefresh: () =>
              ref.refresh(projectProposalsProvider(projectId).future),
          child: PListView(
            h: PSpace.gutter,
            children: [
              const PLargeTitle('지원자'),
              if (list.isEmpty)
                const PEmptyState(
                  icon: Icons.person_search_rounded,
                  title: '아직 지원자가 없어요',
                  mood: PomatoMood.sleepy,
                  description: '지원서가 도착하면 채팅으로 알려드릴게요',
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                  child: Text(
                    '지원서 ${list.length}개 · 한 명을 선택하면 작업이 시작돼요',
                    style: PTypo.footnote.c(p.fgSecondary),
                  ),
                ),
                for (final (i, pr) in list.indexed) ...[
                  PEntrance(
                    index: i,
                    child: _ProposalCard(
                      proposal: pr,
                      projectId: projectId,
                      canSelect: open,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProposalCard extends ConsumerStatefulWidget {
  const _ProposalCard({
    required this.proposal,
    required this.projectId,
    required this.canSelect,
  });
  final Proposal proposal;
  final String projectId;
  final bool canSelect;

  @override
  ConsumerState<_ProposalCard> createState() => _ProposalCardState();
}

class _ProposalCardState extends ConsumerState<_ProposalCard> {
  bool _expanded = false;
  bool _busy = false;

  Future<void> _accept() async {
    final f = widget.proposal.freelancer!;
    final ok = await showPConfirm(
      context,
      title: '${f.nickname}님을 선택할까요?',
      description: '선택하면 작업이 시작되고,\n다른 지원자는 미선택 처리돼요.',
      confirmLabel: '선택하기',
    );
    if (!ok) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(projectRepositoryProvider)
          .acceptProposal(widget.proposal.id);
      invalidateProjectData(ref, projectId: widget.projectId);
      if (mounted) {
        showPCelebrate(
          context,
          '${f.nickname}님과 작업 시작!',
          mood: PomatoMood.love,
        );
      }
    } catch (e) {
      if (mounted) showPToast(context, e.toString(), icon: Icons.error_rounded);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject() async {
    final ok = await showPConfirm(
      context,
      title: '이 지원서를 거절할까요?',
      confirmLabel: '거절',
      destructive: true,
    );
    if (!ok) return;
    try {
      await ref
          .read(projectRepositoryProvider)
          .rejectProposal(widget.proposal.id);
      ref.invalidate(projectProposalsProvider(widget.projectId));
    } catch (e) {
      if (mounted) showPToast(context, e.toString(), icon: Icons.error_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final pr = widget.proposal;
    final f = pr.freelancer!;
    final pending = pr.status == ProposalStatus.pending;

    return PCard(
      highlight: pr.status == ProposalStatus.accepted ? p.primary : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PPressable(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => UserProfilePage(userId: f.id)),
            ),
            haptic: false,
            pressedScale: 0.98,
            semanticLabel: '${f.nickname} 프로필',
            child: Row(
              children: [
                PAvatar(imageUrl: f.profileImage, name: f.nickname, size: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.nickname, style: PTypo.headline.c(p.fg)),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          PRating(
                            value: f.ratingAvg,
                            count: f.reviewCount ?? 0,
                            size: 13,
                          ),
                          Text(
                            '  ·  ${timeAgo(pr.createdAt)}',
                            style: PTypo.footnote.c(p.fgSecondary),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!pending) PBadge(pr.status.label, tone: pr.status.tone),
                if (pending && widget.canSelect)
                  IconButton(
                    tooltip: '더보기',
                    icon: Icon(Icons.more_horiz_rounded, color: p.fgSecondary),
                    onPressed: () => showPActionSheet(context, [
                      PActionItem(
                        '거절하기',
                        _reject,
                        destructive: true,
                        icon: Icons.close_rounded,
                      ),
                    ]),
                  ),
              ],
            ),
          ),
          if (f.skills.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [for (final s in f.skills.take(5)) PTag(s)],
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: p.fill,
              borderRadius: BorderRadius.circular(PRadius.md),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Metric(label: '제안 금액', value: formatWon(pr.price)),
                ),
                Container(width: 0.5, height: 30, color: p.separator),
                Expanded(
                  child: _Metric(label: '작업 기간', value: '${pr.durationDays}일'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: AnimatedSize(
              duration: PMotion.normal,
              curve: PMotion.curve,
              alignment: Alignment.topCenter,
              child: Text(
                pr.message,
                style: PTypo.subhead.c(p.fgSecondary),
                maxLines: _expanded ? null : 3,
                overflow: _expanded ? null : TextOverflow.ellipsis,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: PButton(
                  label: '채팅',
                  size: PButtonSize.medium,
                  variant: PButtonVariant.secondary,
                  icon: Icons.chat_bubble_rounded,
                  onPressed: pr.chatRoomId == null
                      ? null
                      : () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ChatRoomPage(roomId: pr.chatRoomId!),
                          ),
                        ),
                ),
              ),
              if (pending && widget.canSelect) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: PButton(
                    label: '선택하기',
                    size: PButtonSize.medium,
                    loading: _busy,
                    onPressed: _accept,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Column(
      children: [
        Text(label, style: PTypo.caption.c(p.fgSecondary)),
        const SizedBox(height: 2),
        Text(value, style: PTypo.headline.c(p.fg)),
      ],
    );
  }
}
