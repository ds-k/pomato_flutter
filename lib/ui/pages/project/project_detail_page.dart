import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../data/models/project.dart';
import '../../../design/design.dart';
import '../../providers/providers.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../../widgets/auth_guard.dart';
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
  int _burst = 0;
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
      if (mounted) showPToast(context, e.toString(), icon: Icons.error_rounded);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleLike(ProjectDetail pr) async {
    if (!await ensureLoggedIn(context, ref)) return;
    final current = _like ?? (isLiked: pr.isLiked, likeCount: pr.likeCount);
    final next = !current.isLiked;
    setState(() {
      _like = (isLiked: next, likeCount: current.likeCount + (next ? 1 : -1));
      if (next) _burst++;
    });
    try {
      final res = await ref.read(projectRepositoryProvider).setLike(_id, next);
      if (mounted) setState(() => _like = res);
      ref.invalidate(myProjectsProvider('liked'));
    } catch (e) {
      if (mounted) {
        setState(() => _like = current);
        showPToast(context, e.toString(), icon: Icons.error_rounded);
      }
    }
  }

  Future<void> _openChat(ProjectDetail pr) async {
    if (!await ensureLoggedIn(context, ref)) return;
    if (!mounted) return;
    await _guard(() async {
      String? roomId = pr.myChatRoomId;
      if (pr.isOwner) {
        final proposals = await ref
            .read(projectRepositoryProvider)
            .proposals(_id);
        roomId = proposals
            .where((x) => x.status == ProposalStatus.accepted)
            .firstOrNull
            ?.chatRoomId;
      } else {
        roomId ??= (await ref.read(chatRepositoryProvider).open(_id)).id;
      }
      if (roomId == null || !mounted) return;
      final id = roomId;
      await Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => ChatRoomPage(roomId: id)));
      _reload();
    });
  }

  Future<void> _propose() async {
    if (!await ensureLoggedIn(context, ref)) return;
    if (!mounted) return;
    final fresh = await ref.refresh(projectDetailProvider(_id).future);
    if (!mounted) return;
    if (!fresh.canPropose) {
      showPToast(
        context,
        fresh.isOwner ? '내 의뢰에는 지원할 수 없어요' : '이미 지원한 의뢰예요',
        icon: Icons.info_rounded,
      );
      return;
    }
    final roomId = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ProposalFormPage(project: fresh),
      ),
    );
    _reload();
    if (roomId != null && mounted) {
      showPCelebrate(context, '지원서를 보냈어요!', mood: PomatoMood.wink);
    }
  }

  Future<void> _complete() async {
    final ok = await showPConfirm(
      context,
      title: '작업을 완료할까요?',
      description: '완료 후에는 되돌릴 수 없어요.\n결과물을 모두 받으셨는지 확인해주세요.',
      confirmLabel: '완료하기',
    );
    if (!ok) return;
    await _guard(() async {
      await ref.read(projectRepositoryProvider).complete(_id);
      _reload();
      await ref.read(sessionProvider.notifier).refreshMe();
      if (mounted) showPCelebrate(context, '작업 완료! 수고하셨어요');
    });
  }

  Future<void> _writeReview(ProjectDetail pr) async {
    final target = pr.isOwner ? pr.freelancer : pr.client;
    if (target == null) return;
    final done = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => ReviewWritePage(projectId: _id, target: target),
      ),
    );
    if (done == true) _reload();
  }

  void _showOwnerMenu(ProjectDetail pr) {
    showPActionSheet(context, [
      if (pr.status == ProjectStatus.open)
        PActionItem('수정하기', icon: Icons.edit_rounded, () async {
          final updated = await Navigator.of(context).push<String>(
            MaterialPageRoute(
              fullscreenDialog: true,
              builder: (_) => ProjectFormPage(initial: pr),
            ),
          );
          if (updated != null) _reload();
        }),
      if (pr.status == ProjectStatus.open)
        PActionItem('모집 마감하기', icon: Icons.do_not_disturb_on_rounded, () async {
          final ok = await showPConfirm(
            context,
            title: '모집을 마감할까요?',
            description: '대기중인 지원서는 모두 미선택 처리돼요.',
            confirmLabel: '마감하기',
          );
          if (!ok) return;
          await _guard(() async {
            await ref.read(projectRepositoryProvider).close(_id);
            _reload();
          });
        }),
      if (pr.status != ProjectStatus.inProgress)
        PActionItem(
          '삭제하기',
          icon: Icons.delete_rounded,
          destructive: true,
          () async {
            final ok = await showPConfirm(
              context,
              title: '의뢰를 삭제할까요?',
              description: '지원서와 채팅도 함께 삭제돼요.',
              confirmLabel: '삭제',
              destructive: true,
            );
            if (!ok) return;
            await _guard(() async {
              await ref.read(projectRepositoryProvider).delete(_id);
              invalidateProjectData(ref);
              if (mounted) {
                Navigator.of(context).pop();
                showPToast(context, '의뢰를 삭제했어요', icon: Icons.delete_rounded);
              }
            });
          },
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(projectDetailProvider(_id));
    final pr = async.value;

    return PScaffold(
      title: pr?.title,
      largeTitle: true,
      actions: [
        if (pr != null && pr.isOwner)
          PGlassIconButton(
            icon: Icons.more_horiz_rounded,
            tooltip: '더보기',
            onTap: () => _showOwnerMenu(pr),
          ),
      ],
      bottomBar: pr == null ? null : _bottomBar(pr),
      body: async.when(
        loading: () => const PLoading(),
        error: (e, _) => PErrorState(error: e, onRetry: _reload),
        data: (pr) => RefreshIndicator.adaptive(
          onRefresh: () async => _reload(),
          child: _Body(project: pr),
        ),
      ),
    );
  }

  Widget _bottomBar(ProjectDetail pr) {
    final p = context.p;
    final like = _like ?? (isLiked: pr.isLiked, likeCount: pr.likeCount);

    if (pr.isOwner) {
      return PFloatingBar(
        child: switch (pr.status) {
          ProjectStatus.open => PButton(
            label: pr.proposalCount == 0
                ? '아직 지원자가 없어요'
                : '지원자 ${pr.proposalCount}명 보기',
            icon: Icons.people_alt_rounded,
            onPressed: pr.proposalCount == 0
                ? null
                : () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProposalsPage(projectId: _id),
                      ),
                    );
                    _reload();
                  },
          ),
          ProjectStatus.inProgress => Row(
            children: [
              Expanded(
                child: PButton(
                  label: '채팅',
                  icon: Icons.chat_bubble_rounded,
                  variant: PButtonVariant.secondary,
                  onPressed: _busy ? null : () => _openChat(pr),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PButton(
                  label: '작업 완료',
                  icon: Icons.check_rounded,
                  loading: _busy,
                  onPressed: _complete,
                ),
              ),
            ],
          ),
          ProjectStatus.completed =>
            pr.hasReviewed
                ? const PButton(label: '후기를 남겼어요', onPressed: null)
                : PButton(
                    label: '작업자에게 후기 남기기',
                    icon: Icons.star_rounded,
                    onPressed: () => _writeReview(pr),
                  ),
          ProjectStatus.cancelled => const PButton(
            label: '모집이 마감된 의뢰예요',
            onPressed: null,
          ),
        },
      );
    }

    if (pr.isAssignee) {
      return PFloatingBar(
        child: pr.status == ProjectStatus.completed
            ? (pr.hasReviewed
                  ? const PButton(label: '후기를 남겼어요', onPressed: null)
                  : PButton(
                      label: '의뢰인에게 후기 남기기',
                      icon: Icons.star_rounded,
                      onPressed: () => _writeReview(pr),
                    ))
            : PButton(
                label: '채팅하기',
                icon: Icons.chat_bubble_rounded,
                loading: _busy,
                onPressed: () => _openChat(pr),
              ),
      );
    }

    final proposed =
        pr.myProposal != null &&
        pr.myProposal!.status != ProposalStatus.withdrawn;
    return PFloatingBar(
      child: Row(
        children: [
          PPressable(
            onTap: () => _toggleLike(pr),
            semanticLabel: like.isLiked ? '관심 해제' : '관심 추가',
            pressedScale: 0.85,
            child: SizedBox(
              width: 48,
              height: 54,
              child: PBurst(
                trigger: _burst,
                child: AnimatedSwitcher(
                  duration: PMotion.normal,
                  transitionBuilder: (c, a) => ScaleTransition(
                    scale: CurvedAnimation(parent: a, curve: PMotion.spring),
                    child: c,
                  ),
                  child: Icon(
                    like.isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey(like.isLiked),
                    color: like.isLiked ? p.primary : p.fg,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  child: Text(
                    formatWon(pr.budget),
                    style: PTypo.headline.c(p.fg),
                  ),
                ),
                Text(
                  pr.negotiable ? '금액 협의 가능' : '금액 협의 불가',
                  style: PTypo.caption.c(
                    pr.negotiable ? p.fgBrand : p.fgSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (pr.status != ProjectStatus.open)
            const PButton(
              label: '모집 마감',
              expand: false,
              size: PButtonSize.medium,
              onPressed: null,
            )
          else if (proposed)
            PButton(
              label: '채팅하기',
              expand: false,
              size: PButtonSize.medium,
              loading: _busy,
              onPressed: () => _openChat(pr),
            )
          else ...[
            PButton(
              label: '문의',
              expand: false,
              size: PButtonSize.medium,
              variant: PButtonVariant.secondary,
              onPressed: _busy ? null : () => _openChat(pr),
            ),
            const SizedBox(width: 6),
            PButton(
              label: '지원하기',
              expand: false,
              size: PButtonSize.medium,
              onPressed: _propose,
            ),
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
    final p = context.p;
    final pr = project;
    final insets = MediaQuery.paddingOf(context);
    final dday = pr.status == ProjectStatus.open ? dDay(pr.deadline) : null;

    return ListView(
      // 히어로가 떠 있는 내비게이션 바 아래까지 깔리도록 상단 여백은 직접 관리
      padding: EdgeInsets.only(bottom: insets.bottom),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        _Hero(project: pr, topInset: insets.top),
        Transform.translate(
          offset: const Offset(0, -28),
          child: Container(
            decoration: BoxDecoration(
              color: p.bg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(PRadius.sheet),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    PBadge(pr.status.label, tone: pr.status.tone),
                    if (dday != null) ...[
                      const SizedBox(width: 6),
                      PBadge(
                        dday,
                        tone: dday == 'D-Day'
                            ? PBadgeTone.danger
                            : PBadgeTone.neutral,
                      ),
                    ],
                    const SizedBox(width: 8),
                    Text(
                      '${pr.category.label} · ${timeAgo(pr.createdAt)}',
                      style: PTypo.footnote.c(p.fgSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(pr.title, style: PTypo.title1.c(p.fg)),
                const SizedBox(height: 18),
                _PersonRow(
                  name: pr.client.nickname,
                  image: pr.client.profileImage,
                  caption: '의뢰인 · 의뢰 ${pr.clientStats.postedCount}건',
                  trailing: PRating(
                    value: pr.clientStats.ratingAvg,
                    count: pr.clientStats.reviewCount,
                  ),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => UserProfilePage(userId: pr.client.id),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: p.fill,
                    borderRadius: BorderRadius.circular(PRadius.lg),
                  ),
                  child: Column(
                    children: [
                      PInfoRow(
                        label: '예산',
                        value:
                            '${formatWon(pr.budget)}${pr.negotiable ? ' · 협의 가능' : ''}',
                        strong: true,
                      ),
                      PInfoRow(
                        label: '마감일',
                        value: pr.deadline == null
                            ? '협의'
                            : formatDate(pr.deadline!),
                      ),
                      PInfoRow(label: '분야', value: pr.category.label),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  pr.description,
                  style: PTypo.body.copyWith(color: p.fg, height: 1.7),
                ),
                const SizedBox(height: 24),
                Text(
                  '지원 ${pr.proposalCount} · 채팅 ${pr.chatCount} · 관심 ${pr.likeCount} · 조회 ${pr.viewCount}',
                  style: PTypo.footnote.c(p.fgTertiary),
                ),
                if (pr.freelancer != null) ...[
                  PSectionHeader(
                    pr.status == ProjectStatus.completed
                        ? '작업한 프리랜서'
                        : '작업중인 프리랜서',
                    padding: const EdgeInsets.only(top: 28, bottom: 12),
                  ),
                  _PersonRow(
                    name: pr.freelancer!.nickname,
                    image: pr.freelancer!.profileImage,
                    caption: '프리랜서',
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            UserProfilePage(userId: pr.freelancer!.id),
                      ),
                    ),
                  ),
                ],
                if (pr.myProposal != null && !pr.isOwner) ...[
                  PSectionHeader(
                    '내 지원서',
                    trailing: PBadge(
                      pr.myProposal!.status.label,
                      tone: pr.myProposal!.status.tone,
                    ),
                    padding: const EdgeInsets.only(top: 28, bottom: 12),
                  ),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: p.primarySoft,
                      borderRadius: BorderRadius.circular(PRadius.lg),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${formatWon(pr.myProposal!.price)} · ${pr.myProposal!.durationDays}일',
                          style: PTypo.headline.c(p.fg),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          pr.myProposal!.message,
                          style: PTypo.subhead.c(p.fgSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// 분야 색 플랫 히어로 + 콘텐츠 시트 위에 걸터앉은 포마토 (상태에 따라 표정이 바뀐다)
class _Hero extends StatelessWidget {
  const _Hero({required this.project, required this.topInset});
  final ProjectDetail project;
  final double topInset;

  PomatoMood get _mood => switch (project.status) {
    ProjectStatus.open => PomatoMood.happy,
    ProjectStatus.inProgress => PomatoMood.wink,
    ProjectStatus.completed => PomatoMood.cheer,
    ProjectStatus.cancelled => PomatoMood.sleepy,
  };

  // 모집중: 손 흔들며 환영 / 진행중: 헤드폰 끼고 작업 / 완료: 만세 / 마감: 엎드려 쉬기
  PomatoPose get _pose => switch (project.status) {
    ProjectStatus.open => PomatoPose.wave,
    ProjectStatus.inProgress => PomatoPose.idle,
    ProjectStatus.completed => PomatoPose.cheer,
    ProjectStatus.cancelled => PomatoPose.rest,
  };

  @override
  Widget build(BuildContext context) {
    final c = project.category;
    final shade = PEdge.of(c.color, amount: 0.12);
    return SizedBox(
      height: topInset + 190,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: ColoredBox(color: c.color)),
          // 단색 도형으로만 구성한 배경 패턴
          Positioned(
            right: -70,
            top: topInset - 30,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(shape: BoxShape.circle, color: shade),
            ),
          ),
          Positioned(
            left: -30,
            bottom: 10,
            child: Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(PRadius.lg),
                color: shade,
              ),
              transform: Matrix4.rotationZ(0.3),
            ),
          ),
          Positioned(
            left: 22,
            bottom: 52,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(PRadius.lg),
                boxShadow: PEdge.shadow(
                  PEdge.of(c.color, amount: 0.35),
                  depth: 4,
                ),
              ),
              child: Icon(c.icon, color: c.color, size: 36),
            ),
          ),
          Positioned(
            right: 22,
            bottom: 30, // 콘텐츠 시트(-28) 위에 걸터앉도록
            child: PMascot(
              size: 84,
              mood: _mood,
              pose: _pose,
              prop: project.status == ProjectStatus.inProgress
                  ? PomatoProp.headphones
                  : PomatoProp.none,
              animate: true,
              semanticLabel: '포마토 (${project.status.label})',
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  const _PersonRow({
    required this.name,
    required this.caption,
    this.image,
    this.trailing,
    this.onTap,
  });

  final String name;
  final String caption;
  final String? image;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return PPressable(
      onTap: onTap,
      haptic: false,
      pressedScale: 0.98,
      semanticLabel: '$name 프로필',
      child: Row(
        children: [
          PAvatar(imageUrl: image, name: name, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: PTypo.headline.c(p.fg)),
                Text(caption, style: PTypo.footnote.c(p.fgSecondary)),
              ],
            ),
          ),
          trailing ?? Icon(Icons.chevron_right_rounded, color: p.fgTertiary),
        ],
      ),
    );
  }
}
