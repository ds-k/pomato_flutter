import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/format.dart';
import '../../data/models/project.dart';
import '../../design/design.dart';
import '../pages/login/widget/login_bottom_sheet.dart';
import '../pages/profile/profile_edit_page.dart';
import '../pages/project/project_detail_page.dart';
import '../pages/project/project_form_page.dart';
import '../pages/project/proposals_page.dart';
import '../viewmodels/project_viewmodels.dart';
import '../viewmodels/session_viewmodel.dart';

class Suggestion {
  const Suggestion({
    required this.id,
    required this.title,
    required this.body,
    required this.cta,
    required this.open,
    this.mood = PomatoMood.happy,
  });

  /// 같은 제안을 닫으면 다시 보이지 않도록 구분하는 키
  final String id;
  final String title;
  final String body;
  final String cta;
  final void Function(BuildContext context) open;
  final PomatoMood mood;
}

/// 지금 사용자에게 가장 도움이 될 다음 행동 하나를 고른다.
Suggestion? pickSuggestion(WidgetRef ref, List<ProjectItem> feed) {
  final session = ref.watch(sessionProvider);
  final me = session.me;
  if (me == null) {
    return Suggestion(
      id: 'guest',
      title: '반가워요, 저는 포마토예요!',
      body: '로그인하면 의뢰를 올리고 지원할 수 있어요.\n마음에 드는 의뢰가 있는지 함께 둘러봐요.',
      cta: '로그인하기',
      mood: PomatoMood.wink,
      open: showLoginBottomSheet,
    );
  }

  final mine =
      ref.watch(myProjectsProvider('client')).value ?? const <ProjectItem>[];
  final waiting = mine
      .where((x) => x.status == ProjectStatus.open && x.proposalCount > 0)
      .firstOrNull;
  if (waiting != null) {
    return Suggestion(
      id: 'waiting-${waiting.id}-${waiting.proposalCount}',
      title: '지원서 ${waiting.proposalCount}개가 기다려요',
      body: "'${waiting.title}'에 프리랜서들이 지원했어요.\n후기와 제안 금액을 비교해보고 골라보세요.",
      cta: '지원자 보기',
      mood: PomatoMood.wow,
      open: (c) => Navigator.of(c).push(
        MaterialPageRoute(builder: (_) => ProposalsPage(projectId: waiting.id)),
      ),
    );
  }

  final working = mine
      .where((x) => x.status == ProjectStatus.inProgress)
      .firstOrNull;
  if (working != null) {
    return Suggestion(
      id: 'working-${working.id}',
      title: '작업이 진행 중이에요',
      body: "'${working.title}' 작업자와 채팅으로\n진행 상황을 확인해보세요.",
      cta: '의뢰 보기',
      open: (c) => Navigator.of(c).push(
        MaterialPageRoute(
          builder: (_) => ProjectDetailPage(projectId: working.id),
        ),
      ),
    );
  }

  if (me.isFreelancer && me.skills.isEmpty) {
    return Suggestion(
      id: 'skills',
      title: '스킬을 알려주세요',
      body: '프로필에 스킬을 추가하면\n의뢰인이 나를 더 잘 알아볼 수 있어요.',
      cta: '프로필 수정',
      open: (c) => Navigator.of(c).push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => const ProfileEditPage(),
        ),
      ),
    );
  }

  final now = DateTime.now();
  final urgent = feed
      .where(
        (x) =>
            x.status == ProjectStatus.open &&
            x.client.id != me.id &&
            x.deadline != null &&
            x.deadline!.difference(now).inDays <= 7,
      )
      .firstOrNull;
  if (urgent != null) {
    return Suggestion(
      id: 'urgent-${urgent.id}',
      title: '마감이 얼마 안 남았어요',
      body:
          "'${urgent.title}' 의뢰가 ${dDay(urgent.deadline)} 이에요.\n관심 있다면 지금 지원해보세요!",
      cta: '의뢰 보기',
      mood: PomatoMood.wow,
      open: (c) => Navigator.of(c).push(
        MaterialPageRoute(
          builder: (_) => ProjectDetailPage(projectId: urgent.id),
        ),
      ),
    );
  }

  if (mine.isEmpty) {
    return Suggestion(
      id: 'first',
      title: '첫 의뢰를 올려볼까요?',
      body: '작은 일이라도 괜찮아요.\n3분이면 의뢰를 올릴 수 있어요.',
      cta: '의뢰하기',
      mood: PomatoMood.wink,
      open: (c) => Navigator.of(c).push(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (_) => const ProjectFormPage(),
        ),
      ),
    );
  }
  return null;
}

/// 닫은 제안 (앱 실행 동안 유지)
class _Dismissed extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};
  void add(String id) => state = {...state, id};
}

final _dismissedProvider = NotifierProvider<_Dismissed, Set<String>>(
  _Dismissed.new,
);

/// '포마토의 제안' — 안경 쓴 포마토가 다음 행동을 알려주는 캐릭터 카드
class SuggestionCard extends ConsumerWidget {
  const SuggestionCard({super.key, required this.feed});
  final List<ProjectItem> feed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = pickSuggestion(ref, feed);
    final dismissed = ref.watch(_dismissedProvider);
    final p = context.p;

    return AnimatedSize(
      duration: PMotion.normal,
      curve: PMotion.curve,
      alignment: Alignment.topCenter,
      child: s == null || dismissed.contains(s.id)
          ? const SizedBox(width: double.infinity)
          : PEntrance(
              key: ValueKey(s.id),
              delay: const Duration(milliseconds: 200),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  PSpace.gutter,
                  20,
                  PSpace.gutter,
                  14,
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 16, 112, 16),
                      decoration: BoxDecoration(
                        color: p.isDark
                            ? const Color(0xFF2A1F45)
                            : PScale.lavender50,
                        borderRadius: BorderRadius.circular(PRadius.xl),
                        border: Border.all(
                          color: PScale.lavender.withValues(alpha: 0.5),
                          width: 1.2,
                        ),
                        boxShadow: PEdge.shadow(
                          PScale.lavender.withValues(
                            alpha: p.isDark ? 0.35 : 0.45,
                          ),
                          depth: 4,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                size: 14,
                                color: p.isDark
                                    ? PScale.lavender
                                    : PScale.lavender700,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '포마토의 제안',
                                style: PTypo.caption.c(
                                  p.isDark
                                      ? PScale.lavender
                                      : PScale.lavender700,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(s.title, style: PTypo.title3.c(p.fg)),
                          const SizedBox(height: 4),
                          Text(s.body, style: PTypo.footnote.c(p.fgSecondary)),
                          const SizedBox(height: 12),
                          PPressable(
                            onTap: () => s.open(context),
                            semanticLabel: s.cta,
                            pressedScale: 0.94,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: p.fg,
                                borderRadius: BorderRadius.circular(
                                  PRadius.full,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    s.cta,
                                    style: PTypo.subheadStrong.c(p.bg),
                                  ),
                                  const SizedBox(width: 2),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 18,
                                    color: p.bg,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 카드 밖으로 튀어나온 안경 쓴 포마토
                    Positioned(
                      right: -6,
                      bottom: -2,
                      child: PMascot(
                        size: 118,
                        mood: s.mood,
                        pose: PomatoPose.wave,
                        prop: PomatoProp.glasses,
                        animate: true,
                      ),
                    ),
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Semantics(
                        button: true,
                        label: '제안 닫기',
                        child: GestureDetector(
                          onTap: () =>
                              ref.read(_dismissedProvider.notifier).add(s.id),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: p.fgTertiary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
