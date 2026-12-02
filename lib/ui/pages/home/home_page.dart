import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/models/category.dart';
import '../../../design/design.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../widgets/project_widgets.dart';
import '../../widgets/suggestion_card.dart';
import '../project/project_detail_page.dart';
import 'search_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  ProjectCategory? _category;

  /// 이미 등장 모션을 보여준 의뢰 (스크롤로 다시 보일 때는 재생하지 않음)
  final _seen = <String>{};

  FeedQuery get _query => (category: _category?.key, query: null);

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.pixels > n.metrics.maxScrollExtent - 500) {
      ref.read(feedProvider(_query).notifier).loadMore();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(feedProvider(_query));

    final header = [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 2, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const PLogoLockup(height: 30),
            const SizedBox(height: 6),
            Text(
              '오늘 올라온 작은 의뢰들',
              style: PTypo.subhead.c(context.p.fgSecondary),
            ),
          ],
        ),
      ),
      SuggestionCard(feed: feed.items),
      SizedBox(
        height: 48,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(
            PSpace.gutter,
            2,
            PSpace.gutter,
            10,
          ),
          children: [
            PChip(
              label: '전체',
              selected: _category == null,
              onTap: () => setState(() => _category = null),
            ),
            for (final c in ProjectCategory.values) ...[
              const SizedBox(width: 8),
              PChip(
                label: c.label,
                icon: c.icon,
                selected: _category == c,
                onTap: () =>
                    setState(() => _category = _category == c ? null : c),
              ),
            ],
          ],
        ),
      ),
    ];

    Widget body;
    if (!feed.initialized && feed.loading) {
      body = ListView(
        children: [...header, const SizedBox(height: 80), const PLoading()],
      );
    } else if (feed.error != null && feed.items.isEmpty) {
      body = ListView(
        children: [
          ...header,
          PErrorState(
            error: feed.error!,
            onRetry: () => ref.read(feedProvider(_query).notifier).refresh(),
          ),
        ],
      );
    } else if (feed.items.isEmpty) {
      body = ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          ...header,
          const PEmptyState(
            icon: Icons.search_off_rounded,
            title: '아직 올라온 의뢰가 없어요',
            mood: PomatoMood.wow,
            description: '아래 + 버튼으로 첫 의뢰를 올려보세요',
          ),
        ],
      );
    } else {
      body = ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: header.length + feed.items.length + (feed.hasMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i < header.length) return header[i];
          final idx = i - header.length;
          if (idx >= feed.items.length) {
            return const Padding(
              padding: EdgeInsets.all(24),
              child: PLoading(),
            );
          }
          final item = feed.items[idx];
          return Column(
            children: [
              if (idx > 0) const PDivider(indent: PSpace.gutter + 106),
              PEntrance(
                index: idx,
                enabled: _seen.add(item.id),
                child: ProjectListTile(
                  project: item,
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProjectDetailPage(projectId: item.id),
                      ),
                    );
                    ref.read(feedProvider(_query).notifier).refresh();
                  },
                ),
              ),
            ],
          );
        },
      );
    }

    return PScaffold(
      title: '포마토',
      largeTitle: true,
      showBack: false,
      actions: [
        PGlassIconButton(
          icon: Icons.search_rounded,
          tooltip: '검색',
          onTap: () =>
              Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const SearchPage())),
        ),
      ],
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: RefreshIndicator.adaptive(
          edgeOffset: MediaQuery.paddingOf(context).top,
          onRefresh: () => ref.read(feedProvider(_query).notifier).refresh(),
          child: body,
        ),
      ),
    );
  }
}
