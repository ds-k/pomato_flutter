import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../data/models/project.dart';
import '../../../design/design.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../../widgets/auth_guard.dart';
import '../../widgets/project_widgets.dart';
import '../layout/layout_page.dart';
import '../project/project_detail_page.dart';

class MyWorkPage extends ConsumerStatefulWidget {
  const MyWorkPage({super.key});

  @override
  ConsumerState<MyWorkPage> createState() => _MyWorkPageState();
}

class _MyWorkPageState extends ConsumerState<MyWorkPage> {
  int _tab = 0;

  Future<void> _refresh() async {
    switch (_tab) {
      case 0:
        ref.invalidate(myProjectsProvider('client'));
        await ref.read(myProjectsProvider('client').future);
      case 1:
        ref.invalidate(myProposalsProvider);
        await ref.read(myProposalsProvider.future);
      default:
        ref.invalidate(myProjectsProvider('freelancer'));
        await ref.read(myProjectsProvider('freelancer').future);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = ref.watch(sessionProvider.select((s) => s.isLoggedIn));
    final header = <Widget>[
      const PLargeTitle('내 작업'),
      if (loggedIn)
        Padding(
          padding: const EdgeInsets.fromLTRB(
            PSpace.gutter,
            0,
            PSpace.gutter,
            8,
          ),
          child: PSegmented(
            segments: const ['올린 의뢰', '지원 내역', '맡은 작업'],
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
        ),
    ];

    final List<Widget> body;
    if (!loggedIn) {
      body = const [
        LoginRequiredView(
          icon: Icons.work_rounded,
          title: '내 작업을 한눈에 확인하세요',
          description: '올린 의뢰, 지원 내역, 진행중인 작업을\n여기서 관리할 수 있어요',
        ),
      ];
    } else if (_tab == 1) {
      body = _proposals();
    } else {
      body = _projects(_tab == 0 ? 'client' : 'freelancer');
    }

    return PScaffold(
      title: '내 작업',
      largeTitle: true,
      showBack: false,
      body: RefreshIndicator.adaptive(
        edgeOffset: MediaQuery.paddingOf(context).top,
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [...header, ...body],
        ),
      ),
    );
  }

  List<Widget> _projects(String type) {
    final async = ref.watch(myProjectsProvider(type));
    return async.when(
      skipLoadingOnRefresh: true,
      loading: () => [const SizedBox(height: 60), const PLoading()],
      error: (e, _) => [
        PErrorState(
          error: e,
          onRetry: () => ref.invalidate(myProjectsProvider(type)),
        ),
      ],
      data: (items) => items.isEmpty
          ? [
              type == 'client'
                  ? const PEmptyState(
                      icon: Icons.edit_note_rounded,
                      title: '올린 의뢰가 없어요',
                      mood: PomatoMood.happy,
                      description: '아래 + 버튼으로 첫 의뢰를 올려보세요',
                    )
                  : PEmptyState(
                      icon: Icons.work_outline_rounded,
                      title: '맡은 작업이 없어요',
                      mood: PomatoMood.wink,
                      description: '마음에 드는 의뢰에 지원해보세요',
                      action: PButton(
                        label: '의뢰 둘러보기',
                        size: PButtonSize.medium,
                        expand: false,
                        variant: PButtonVariant.tinted,
                        onPressed: () =>
                            ref.read(layoutTabProvider.notifier).select(0),
                      ),
                    ),
            ]
          : [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const PDivider(indent: PSpace.gutter + 106),
                PEntrance(
                  key: ValueKey('$type-${items[i].id}'),
                  index: i,
                  child: ProjectListTile(
                    project: items[i],
                    showStatus: true,
                    onTap: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              ProjectDetailPage(projectId: items[i].id),
                        ),
                      );
                      ref.invalidate(myProjectsProvider(type));
                    },
                  ),
                ),
              ],
            ],
    );
  }

  List<Widget> _proposals() {
    final async = ref.watch(myProposalsProvider);
    return async.when(
      skipLoadingOnRefresh: true,
      loading: () => [const SizedBox(height: 60), const PLoading()],
      error: (e, _) => [
        PErrorState(
          error: e,
          onRetry: () => ref.invalidate(myProposalsProvider),
        ),
      ],
      data: (items) => items.isEmpty
          ? const [
              PEmptyState(
                icon: Icons.send_rounded,
                title: '지원한 의뢰가 없어요',
                mood: PomatoMood.happy,
                description: '관심 있는 의뢰에 지원서를 보내보세요',
              ),
            ]
          : [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const PDivider(indent: PSpace.gutter + 70),
                PEntrance(
                  key: ValueKey('p-${items[i].id}'),
                  index: i,
                  child: _ProposalTile(proposal: items[i]),
                ),
              ],
            ],
    );
  }
}

class _ProposalTile extends ConsumerWidget {
  const _ProposalTile({required this.proposal});
  final Proposal proposal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.p;
    final pr = proposal;
    final project = pr.project!;
    return PPressable(
      haptic: false,
      pressedScale: 0.98,
      semanticLabel: '${project.title}, ${pr.status.label}',
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ProjectDetailPage(projectId: project.id),
          ),
        );
        ref.invalidate(myProposalsProvider);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PSpace.gutter,
          vertical: 14,
        ),
        child: Row(
          children: [
            CategoryThumb(project.category, size: 56),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PBadge(pr.status.label, tone: pr.status.tone),
                      const SizedBox(width: 6),
                      Text(
                        timeAgo(pr.createdAt),
                        style: PTypo.caption.c(p.fgTertiary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    project.title,
                    style: PTypo.bodyStrong.c(p.fg),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '내 제안 ${formatWon(pr.price)} · ${pr.durationDays}일 · ${project.client.nickname}',
                    style: PTypo.footnote.c(p.fgSecondary),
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
