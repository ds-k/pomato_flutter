import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../data/models/project.dart';
import '../../../design/design.dart';
import '../../providers/providers.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../../widgets/auth_guard.dart';
import '../../widgets/project_widgets.dart';
import '../chat/chat_room_page.dart';
import '../profile/review_write_page.dart';
import '../profile/user_profile_page.dart';
import 'project_form_page.dart';
import 'proposal_form_page.dart';
import 'proposals_page.dart';

class ProjectDetailPage extends ConsumerStatefulWidget {
  const ProjectDetailPage({super.key, required this.projectId});
  final String projectId;

  @override
  ConsumerState<ProjectDetailPage> createState() => _ProjectDetailPageState();
}

class _ProjectDetailPageState extends ConsumerState<ProjectDetailPage> {
  ({bool isLiked, int likeCount})? _like;
  bool _busy = false;

  String get _id => widget.projectId;

  void _reload() {
    _like = null;
    invalidateProjectData(ref, projectId: _id);
  }

  Future<void> _guard(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) showPToast(context, e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleLike(ProjectDetail p) async {
    if (!await ensureLoggedIn(context, ref)) return;
    final current = _like ?? (isLiked: p.isLiked, likeCount: p.likeCount);
    final next = !current.isLiked;
    setState(() => _like = (isLiked: next, likeCount: current.likeCount + (next ? 1 : -1)));
    try {
      final res = await ref.read(projectRepositoryProvider).setLike(_id, next);
      if (mounted) setState(() => _like = res);
      ref.invalidate(myProjectsProvider('liked'));
      if (mounted && next) showPToast(context, '관심 목록에 추가했어요');
    } catch (e) {
      if (mounted) {
        setState(() => _like = current);
        showPToast(context, e.toString());
      }
    }
  }

  Future<void> _openChat(ProjectDetail p) async {
    if (!await ensureLoggedIn(context, ref)) return;
    if (!mounted) return;
    await _guard(() async {
      String? roomId = p.myChatRoomId;
      if (p.isOwner) {
        final proposals = await ref.read(projectRepositoryProvider).proposals(_id);
        roomId = proposals.where((x) => x.status == ProposalStatus.accepted).firstOrNull?.chatRoomId;
      } else {
        roomId ??= (await ref.read(chatRepositoryProvider).open(_id)).id;
      }
      if (roomId == null || !mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatRoomPage(roomId: roomId!)));
      _reload();
    });
  }

  Future<void> _propose(ProjectDetail p) async {
    if (!await ensureLoggedIn(context, ref)) return;
    if (!mounted) return;
    // 로그인 직후라면 내 의뢰인지 다시 확인
    final fresh = await ref.refresh(projectDetailProvider(_id).future);
    if (!mounted) return;
    if (!fresh.canPropose) {
      showPToast(context, fresh.isOwner ? '내 의뢰에는 지원할 수 없어요' : '이미 지원한 의뢰예요');
      return;
    }
    final roomId = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => ProposalFormPage(project: fresh)),
    );
    _reload();
    if (roomId != null && mounted) {
      showPToast(context, '지원을 완료했어요! 채팅으로 이야기를 이어가 보세요');
    }
  }

  Future<void> _complete() async {
    final ok = await showPConfirm(
      context,
      title: '작업을 완료할까요?',
      description: '완료 후에는 되돌릴 수 없어요. 결과물을 모두 받으셨는지 확인해주세요.',
      confirmLabel: '완료하기',
    );
    if (!ok) return;
    await _guard(() async {
      await ref.read(projectRepositoryProvider).complete(_id);
      _reload();
      await ref.read(sessionProvider.notifier).refreshMe();
      if (mounted) showPToast(context, '작업이 완료되었어요. 후기를 남겨주세요!');
    });
  }

  Future<void> _writeReview(ProjectDetail p) async {
    final target = p.isOwner ? p.freelancer : p.client;
    if (target == null) return;
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ReviewWritePage(projectId: _id, target: target)),
    );
    if (done == true) _reload();
  }

  void _showOwnerMenu(ProjectDetail p) {
    showPActionSheet(context, [
      if (p.status == ProjectStatus.open)
        PActionItem('수정하기', () async {
          final updated = await Navigator.of(context).push<String>(
            MaterialPageRoute(builder: (_) => ProjectFormPage(initial: p)),
          );
          if (updated != null) _reload();
        }),
      if (p.status == ProjectStatus.open)
        PActionItem('모집 마감하기', () async {
          final ok = await showPConfirm(context, title: '모집을 마감할까요?', description: '대기중인 지원서는 모두 미선택 처리돼요.', confirmLabel: '마감하기');
          if (!ok) return;
          await _guard(() async {
            await ref.read(projectRepositoryProvider).close(_id);
            _reload();
          });
        }),
      if (p.status != ProjectStatus.inProgress)
        PActionItem('삭제하기', danger: true, () async {
          final ok = await showPConfirm(context, title: '의뢰를 삭제할까요?', description: '지원서와 채팅도 함께 삭제돼요.', confirmLabel: '삭제', danger: true);
          if (!ok) return;
          await _guard(() async {
            await ref.read(projectRepositoryProvider).delete(_id);
            invalidateProjectData(ref);
            if (mounted) {
              Navigator.of(context).pop();
              showPToast(context, '의뢰를 삭제했어요');
            }
          });
        }),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(projectDetailProvider(_id));
    final p = async.valueOrNull;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (p != null && p.isOwner)
            IconButton(icon: const Icon(Icons.more_vert_rounded), onPressed: () => _showOwnerMenu(p)),
        ],
      ),
      body: async.when(
        loading: () => const PLoading(),
        error: (e, _) => ErrorRetryView(error: e, onRetry: _reload),
        data: (p) => RefreshIndicator(
          color: PColors.primary,
          onRefresh: () async => _reload(),
          child: _Body(project: p),
        ),
      ),
      bottomNavigationBar: p == null ? null : _bottomBar(p),
    );
  }

  Widget? _bottomBar(ProjectDetail p) {
    final like = _like ?? (isLiked: p.isLiked, likeCount: p.likeCount);
    final participant = p.isOwner || p.isAssignee;

    // 의뢰인 화면
    if (p.isOwner) {
      return PBottomBar(
        child: switch (p.status) {
          ProjectStatus.open => PButton(
              label: p.proposalCount == 0 ? '아직 지원자가 없어요' : '지원자 ${p.proposalCount}명 보기',
              onPressed: p.proposalCount == 0
                  ? null
                  : () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ProposalsPage(projectId: _id)),
                      );
                      _reload();
                    },
            ),
          ProjectStatus.inProgress => Row(children: [
              Expanded(child: PButton(label: '채팅하기', variant: PButtonVariant.secondary, onPressed: _busy ? null : () => _openChat(p))),
              const SizedBox(width: 8),
              Expanded(child: PButton(label: '작업 완료', loading: _busy, onPressed: _complete)),
            ]),
          ProjectStatus.completed => p.hasReviewed
              ? const PButton(label: '후기를 남겼어요', onPressed: null)
              : PButton(label: '작업자에게 후기 남기기', onPressed: () => _writeReview(p)),
          ProjectStatus.cancelled => const PButton(label: '모집이 마감된 의뢰예요', onPressed: null),
        },
      );
    }

    // 작업자 화면
    if (participant) {
      return PBottomBar(
        child: p.status == ProjectStatus.completed
            ? (p.hasReviewed
                ? const PButton(label: '후기를 남겼어요', onPressed: null)
                : PButton(label: '의뢰인에게 후기 남기기', onPressed: () => _writeReview(p)))
            : PButton(label: '채팅하기', loading: _busy, onPressed: () => _openChat(p)),
      );
    }

    // 둘러보는 프리랜서 화면 (당근 상세 하단 바 구조)
    final proposed = p.myProposal != null && p.myProposal!.status != ProposalStatus.withdrawn;
    return PBottomBar(
      child: Row(
        children: [
          Semantics(
            button: true,
            label: like.isLiked ? '관심 해제' : '관심 추가',
            child: GestureDetector(
              onTap: () => _toggleLike(p),
              child: Padding(
                padding: const EdgeInsets.only(right: 14),
                child: AnimatedSwitcher(
                  duration: PMotion.fast,
                  transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                  child: Icon(
                    like.isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    key: ValueKey(like.isLiked),
                    color: like.isLiked ? PColors.primary : PColors.fgNeutralMuted,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
          Container(width: 1, height: 36, color: PColors.strokeNeutral),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(formatWon(p.budget), style: PTypo.subtitle1),
                Text(
                  p.negotiable ? '금액 협의 가능' : '금액 협의 불가',
                  style: PTypo.caption2.copyWith(
                    color: p.negotiable ? PColors.fgBrand : PColors.fgNeutralMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (p.status != ProjectStatus.open)
            PButton(label: '모집 마감', expand: false, size: PButtonSize.medium, onPressed: null)
          else if (proposed)
            PButton(label: '지원 완료 · 채팅', expand: false, size: PButtonSize.medium, loading: _busy, onPressed: () => _openChat(p))
          else ...[
            PButton(
              label: '문의',
              expand: false,
              size: PButtonSize.medium,
              variant: PButtonVariant.secondary,
              onPressed: _busy ? null : () => _openChat(p),
            ),
            const SizedBox(width: 6),
            PButton(label: '지원하기', expand: false, size: PButtonSize.medium, onPressed: () => _propose(p)),
          ],
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.project});
  final ProjectDetail project;

  @override
  Widget build(BuildContext context) {
    final p = project;
    final dday = p.status == ProjectStatus.open ? dDay(p.deadline) : null;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        // 의뢰인 프로필
        InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => UserProfilePage(userId: p.client.id)),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(PSpace.gutter, 8, PSpace.gutter, 16),
            child: Row(
              children: [
                PAvatar(imageUrl: p.client.profileImage, name: p.client.nickname, size: 44),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.client.nickname, style: PTypo.label1),
                      const SizedBox(height: 2),
                      Text('의뢰 ${p.clientStats.postedCount}건', style: PTypo.caption1),
                    ],
                  ),
                ),
                PRating(value: p.clientStats.ratingAvg, count: p.clientStats.reviewCount),
              ],
            ),
          ),
        ),
        const ListDivider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(PSpace.gutter, 20, PSpace.gutter, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  PBadge(p.status.label, tone: p.status.tone),
                  const SizedBox(width: 6),
                  if (dday != null) ...[
                    PBadge(dday, tone: dday == 'D-Day' ? PBadgeTone.danger : PBadgeTone.neutral),
                    const SizedBox(width: 6),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Text(p.title, style: PTypo.title2),
              const SizedBox(height: 6),
              Text('${p.category.label} · ${timeAgo(p.createdAt)}', style: PTypo.caption1),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: PColors.bgLayerBasement,
                  borderRadius: BorderRadius.circular(PRadius.r12),
                ),
                child: Column(
                  children: [
                    PInfoRow(label: '예산', value: '${formatWon(p.budget)}${p.negotiable ? ' (협의 가능)' : ''}', valueStyle: PTypo.label2),
                    PInfoRow(label: '마감일', value: p.deadline == null ? '협의' : formatDate(p.deadline!)),
                    PInfoRow(label: '분야', value: p.category.label),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text(p.description, style: PTypo.body1.copyWith(height: 1.65)),
              const SizedBox(height: 24),
              Text(
                '지원 ${p.proposalCount} · 채팅 ${p.chatCount} · 관심 ${p.likeCount} · 조회 ${p.viewCount}',
                style: PTypo.caption1,
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
        if (p.freelancer != null) ...[
          const PSectionDivider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(PSpace.gutter, 20, PSpace.gutter, 8),
            child: Text(p.status == ProjectStatus.completed ? '작업한 프리랜서' : '작업중인 프리랜서', style: PTypo.subtitle2),
          ),
          InkWell(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => UserProfilePage(userId: p.freelancer!.id)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(PSpace.gutter, 8, PSpace.gutter, 24),
              child: Row(
                children: [
                  PAvatar(imageUrl: p.freelancer!.profileImage, name: p.freelancer!.nickname),
                  const SizedBox(width: 10),
                  Expanded(child: Text(p.freelancer!.nickname, style: PTypo.label1)),
                  const Icon(Icons.chevron_right_rounded, color: PColors.fgPlaceholder),
                ],
              ),
            ),
          ),
        ],
        if (p.myProposal != null && !p.isOwner) ...[
          const PSectionDivider(),
          Padding(
            padding: const EdgeInsets.all(PSpace.gutter),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text('내 지원서', style: PTypo.subtitle2),
                  const SizedBox(width: 6),
                  PBadge(p.myProposal!.status.label, tone: p.myProposal!.status.tone),
                ]),
                const SizedBox(height: 10),
                Text(
                  '${formatWon(p.myProposal!.price)} · ${p.myProposal!.durationDays}일',
                  style: PTypo.label2,
                ),
                const SizedBox(height: 6),
                Text(p.myProposal!.message, style: PTypo.body2.copyWith(color: PColors.fgNeutralSubtle)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
