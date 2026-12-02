import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

import '../../../data/models/category.dart';
import '../../../design/design.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../widgets/auth_guard.dart';
import '../../widgets/project_widgets.dart';
import '../project/project_detail_page.dart';
import '../project/project_form_page.dart';
import 'search_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  ProjectCategory? _category;
  final _scroll = ScrollController();
  bool _fabExtended = true;

  FeedQuery get _query => (category: _category?.key, query: null);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final extended = _scroll.position.pixels < 40;
      if (extended != _fabExtended) setState(() => _fabExtended = extended);
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 400) {
        ref.read(feedProvider(_query).notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _write() async {
    if (!await ensureLoggedIn(context, ref)) return;
    if (!mounted) return;
    final created = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const ProjectFormPage()),
    );
    if (created != null && mounted) {
      ref.invalidate(feedProvider);
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProjectDetailPage(projectId: created)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final feed = ref.watch(feedProvider(_query));

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: PSpace.gutter,
        title: Row(
          children: [
            SvgPicture.asset(
              'assets/images/logo/appbar_logo.svg',
              height: 18,
              colorFilter: const ColorFilter.mode(PColors.primary, BlendMode.srcIn),
            ),
            const SizedBox(width: 8),
            Text('포마토', style: PTypo.title3),
          ],
        ),
        actions: [
          IconButton(
            tooltip: '검색',
            icon: const Icon(Icons.search_rounded, size: 26),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchPage())),
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: SizedBox(
            height: 50,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(PSpace.gutter, 4, PSpace.gutter, 12),
              children: [
                PChip(label: '전체', selected: _category == null, onTap: () => setState(() => _category = null)),
                for (final c in ProjectCategory.values) ...[
                  const SizedBox(width: 6),
                  PChip(
                    label: c.label,
                    selected: _category == c,
                    onTap: () => setState(() => _category = _category == c ? null : c),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: AnimatedSwitcher(
        duration: PMotion.fast,
        child: _fabExtended
            ? PFab(key: const ValueKey('ext'), label: '의뢰하기', onPressed: _write)
            : FloatingActionButton(
                key: const ValueKey('mini'),
                backgroundColor: PColors.primary,
                foregroundColor: Colors.white,
                shape: const CircleBorder(),
                onPressed: _write,
                child: const Icon(Icons.add, size: 28),
              ),
      ),
      body: Column(
        children: [
          const Divider(),
          Expanded(child: _buildList(feed)),
        ],
      ),
    );
  }

  Widget _buildList(FeedState feed) {
    if (!feed.initialized && feed.loading) return const PLoading();
    if (feed.error != null && feed.items.isEmpty) {
      return ErrorRetryView(error: feed.error!, onRetry: () => ref.read(feedProvider(_query).notifier).refresh());
    }
    return RefreshIndicator(
      color: PColors.primary,
      onRefresh: () => ref.read(feedProvider(_query).notifier).refresh(),
      child: feed.items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                PEmptyState(
                  icon: Icons.search_off_rounded,
                  title: '아직 올라온 의뢰가 없어요',
                  description: '첫 번째 의뢰를 올려보세요!',
                  action: PButton(label: '의뢰하기', size: PButtonSize.medium, expand: false, onPressed: _write),
                ),
              ],
            )
          : ListView.separated(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: feed.items.length + (feed.hasMore ? 1 : 0),
              separatorBuilder: (_, __) => const ListDivider(),
              itemBuilder: (context, i) {
                if (i >= feed.items.length) {
                  return const Padding(padding: EdgeInsets.all(24), child: PLoading());
                }
                final p = feed.items[i];
                return ProjectListTile(
                  project: p,
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ProjectDetailPage(projectId: p.id)),
                    );
                    ref.read(feedProvider(_query).notifier).refresh();
                  },
                );
              },
            ),
    );
  }
}
