import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../data/models/project.dart';
import '../../../design/design.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../../widgets/auth_guard.dart';
import '../../widgets/project_widgets.dart';
import '../layout/layout_page.dart';
import '../project/project_detail_page.dart';

class MyWorkPage extends ConsumerWidget {
  const MyWorkPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loggedIn = ref.watch(sessionProvider.select((s) => s.isLoggedIn));
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: false,
          titleSpacing: PSpace.gutter,
          title: Text('내 작업', style: PTypo.title3),
          bottom: loggedIn ? const PTabBar(tabs: ['올린 의뢰', '지원 내역', '맡은 작업']) : null,
        ),
        body: !loggedIn
            ? const LoginRequiredView(
                icon: Icons.assignment_outlined,
                title: '내 작업을 한눈에 확인하세요',
                description: '올린 의뢰, 지원 내역, 진행중인 작업을\n여기서 관리할 수 있어요',
              )
            : const TabBarView(
                children: [
                  _ProjectsTab(type: 'client'),
                  _ProposalsTab(),
                  _ProjectsTab(type: 'freelancer'),
                ],
              ),
      ),
    );
  }
}

class _ProjectsTab extends ConsumerWidget {
  const _ProjectsTab({required this.type});
  final String type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myProjectsProvider(type));
    return async.when(
      skipLoadingOnRefresh: true,
      loading: () => const PLoading(),
      error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(myProjectsProvider(type))),
      data: (items) => RefreshIndicator(
        color: PColors.primary,
        onRefresh: () => ref.refresh(myProjectsProvider(type).future),
        child: items.isEmpty
            ? ListView(children: [
                type == 'client'
                    ? const PEmptyState(
                        icon: Icons.edit_note_rounded,
                        title: '올린 의뢰가 없어요',
                        description: '홈에서 의뢰하기를 눌러 첫 의뢰를 올려보세요',
                      )
                    : PEmptyState(
                        icon: Icons.work_outline_rounded,
                        title: '맡은 작업이 없어요',
                        description: '마음에 드는 의뢰에 지원해보세요',
                        action: PButton(
                          label: '의뢰 둘러보기',
                          size: PButtonSize.medium,
                          expand: false,
                          variant: PButtonVariant.primaryLow,
                          onPressed: () => ref.read(layoutTabProvider.notifier).state = 0,
                        ),
                      ),
              ])
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => const ListDivider(),
                itemBuilder: (context, i) => ProjectListTile(
                  project: items[i],
                  showStatus: true,
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ProjectDetailPage(projectId: items[i].id)),
                    );
                    ref.invalidate(myProjectsProvider(type));
                  },
                ),
              ),
      ),
    );
  }
}

class _ProposalsTab extends ConsumerWidget {
  const _ProposalsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myProposalsProvider);
    return async.when(
      skipLoadingOnRefresh: true,
      loading: () => const PLoading(),
      error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(myProposalsProvider)),
      data: (items) => RefreshIndicator(
        color: PColors.primary,
        onRefresh: () => ref.refresh(myProposalsProvider.future),
        child: items.isEmpty
            ? ListView(children: const [
                PEmptyState(
                  icon: Icons.send_outlined,
                  title: '지원한 의뢰가 없어요',
                  description: '관심 있는 의뢰에 지원서를 보내보세요',
                ),
              ])
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => const ListDivider(),
                itemBuilder: (context, i) => _ProposalTile(proposal: items[i]),
              ),
      ),
    );
  }
}

class _ProposalTile extends ConsumerWidget {
  const _ProposalTile({required this.proposal});
  final Proposal proposal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = proposal;
    final project = p.project!;
    return InkWell(
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ProjectDetailPage(projectId: project.id)),
        );
        ref.invalidate(myProposalsProvider);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: PSpace.gutter, vertical: 16),
        child: Row(
          children: [
            CategoryThumb(project.category, size: 56),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    PBadge(p.status.label, tone: p.status.tone),
                    const SizedBox(width: 6),
                    Text(timeAgo(p.createdAt), style: PTypo.caption2),
                  ]),
                  const SizedBox(height: 4),
                  Text(project.title, style: PTypo.body1, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(
                    '내 제안 ${formatWon(p.price)} · ${p.durationDays}일 · ${project.client.nickname}',
                    style: PTypo.caption1,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
