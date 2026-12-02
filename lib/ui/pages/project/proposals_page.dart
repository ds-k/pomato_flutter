import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../data/models/project.dart';
import '../../../design/design.dart';
import '../../providers/providers.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../widgets/auth_guard.dart';
import '../chat/chat_room_page.dart';
import '../profile/user_profile_page.dart';

/// 의뢰인이 받은 지원서 목록
class ProposalsPage extends ConsumerWidget {
  const ProposalsPage({super.key, required this.projectId});
  final String projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(projectProposalsProvider(projectId));
    final project = ref.watch(projectDetailProvider(projectId)).valueOrNull;
    final open = project?.status == ProjectStatus.open;

    return Scaffold(
      backgroundColor: PColors.bgLayerBasement,
      appBar: AppBar(
        title: const Text('지원자'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: async.when(
        loading: () => const PLoading(),
        error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(projectProposalsProvider(projectId))),
        data: (list) => list.isEmpty
            ? const PEmptyState(icon: Icons.person_search_outlined, title: '아직 지원자가 없어요', description: '지원서가 도착하면 채팅으로 알려드릴게요')
            : RefreshIndicator(
                color: PColors.primary,
                onRefresh: () => ref.refresh(projectProposalsProvider(projectId).future),
                child: ListView.separated(
                  padding: const EdgeInsets.all(PSpace.gutter),
                  itemCount: list.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return Text(
                        '지원서 ${list.length}개 · 한 명을 선택하면 작업이 시작돼요',
                        style: PTypo.caption1,
                      );
                    }
                    return _ProposalCard(proposal: list[i - 1], projectId: projectId, canSelect: open);
                  },
                ),
              ),
      ),
    );
  }
}

class _ProposalCard extends ConsumerStatefulWidget {
  const _ProposalCard({required this.proposal, required this.projectId, required this.canSelect});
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
      description: '선택하면 작업이 시작되고, 다른 지원자는 미선택 처리돼요.',
      confirmLabel: '선택하기',
    );
    if (!ok) return;
    setState(() => _busy = true);
    try {
      await ref.read(projectRepositoryProvider).acceptProposal(widget.proposal.id);
      invalidateProjectData(ref, projectId: widget.projectId);
      if (mounted) showPToast(context, '${f.nickname}님과 작업을 시작해요!');
    } catch (e) {
      if (mounted) showPToast(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject() async {
    final ok = await showPConfirm(context, title: '이 지원서를 거절할까요?', confirmLabel: '거절', danger: true);
    if (!ok) return;
    try {
      await ref.read(projectRepositoryProvider).rejectProposal(widget.proposal.id);
      ref.invalidate(projectProposalsProvider(widget.projectId));
    } catch (e) {
      if (mounted) showPToast(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.proposal;
    final f = p.freelancer!;
    final pending = p.status == ProposalStatus.pending;

    return Container(
      decoration: BoxDecoration(
        color: PColors.bgLayerDefault,
        borderRadius: BorderRadius.circular(PRadius.r12),
        border: p.status == ProposalStatus.accepted ? Border.all(color: PColors.primary, width: 1.5) : null,
      ),
      padding: const EdgeInsets.all(PSpace.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => UserProfilePage(userId: f.id))),
            child: Row(
              children: [
                PAvatar(imageUrl: f.profileImage, name: f.nickname, size: 44),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(f.nickname, style: PTypo.label1),
                      const SizedBox(height: 2),
                      Row(children: [
                        PRating(value: f.ratingAvg, count: f.reviewCount ?? 0, size: 13),
                        Text(' · ${timeAgo(p.createdAt)}', style: PTypo.caption2),
                      ]),
                    ],
                  ),
                ),
                if (p.status != ProposalStatus.pending) PBadge(p.status.label, tone: p.status.tone),
                if (pending && widget.canSelect)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.more_horiz_rounded, color: PColors.fgNeutralMuted),
                    onPressed: () => showPActionSheet(context, [PActionItem('거절하기', _reject, danger: true)]),
                  ),
              ],
            ),
          ),
          if (f.skills.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 6, runSpacing: 6, children: [for (final s in f.skills.take(5)) PTag(s)]),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _Metric(label: '제안 금액', value: formatWon(p.price))),
              Container(width: 1, height: 32, color: PColors.strokeDivider),
              Expanded(child: _Metric(label: '작업 기간', value: '${p.durationDays}일')),
            ],
          ),
          const SizedBox(height: 14),
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Text(
              p.message,
              style: PTypo.body2.copyWith(color: PColors.fgNeutralSubtle),
              maxLines: _expanded ? null : 3,
              overflow: _expanded ? null : TextOverflow.ellipsis,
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
                  leading: const Icon(Icons.chat_bubble_outline_rounded),
                  onPressed: p.chatRoomId == null
                      ? null
                      : () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatRoomPage(roomId: p.chatRoomId!))),
                ),
              ),
              if (pending && widget.canSelect) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: PButton(label: '선택하기', size: PButtonSize.medium, loading: _busy, onPressed: _accept),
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
    return Column(
      children: [
        Text(label, style: PTypo.caption2),
        const SizedBox(height: 2),
        Text(value, style: PTypo.subtitle2),
      ],
    );
  }
}
