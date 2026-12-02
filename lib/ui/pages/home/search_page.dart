import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../widgets/project_widgets.dart';
import '../project/project_detail_page.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _controller = TextEditingController();
  String? _submitted;

  static const _suggestions = ['로고', '상세페이지', '홈페이지', '영상 편집', '번역', '블로그'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String text) {
    final q = text.trim();
    if (q.isEmpty) return;
    _controller.text = q;
    FocusScope.of(context).unfocus();
    setState(() => _submitted = q);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final field = Padding(
      padding: const EdgeInsets.fromLTRB(PSpace.gutter, 4, PSpace.gutter, 8),
      child: PTextField(
        controller: _controller,
        autofocus: true,
        hint: '어떤 도움이 필요하세요?',
        prefixIcon: Icons.search_rounded,
        textInputAction: TextInputAction.search,
        onSubmitted: _search,
      ),
    );

    final List<Widget> content;
    if (_submitted == null) {
      content = [
        PSectionHeader(
          '추천 검색어',
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PSpace.gutter),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in _suggestions)
                PChip(label: s, onTap: () => _search(s)),
            ],
          ),
        ),
      ];
    } else {
      final key = (category: null, query: _submitted);
      final feed = ref.watch(feedProvider(key));
      if (!feed.initialized && feed.loading) {
        content = [const SizedBox(height: 60), const PLoading()];
      } else if (feed.items.isEmpty) {
        content = [
          PEmptyState(
            icon: Icons.search_off_rounded,
            title: "'$_submitted' 결과가 없어요",
            mood: PomatoMood.wow,
            description: '다른 검색어로 찾아보세요',
          ),
        ];
      } else {
        content = [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Text(
              '의뢰 ${feed.items.length}${feed.hasMore ? '+' : ''}개',
              style: PTypo.footnote.c(p.fgSecondary),
            ),
          ),
          for (var i = 0; i < feed.items.length; i++) ...[
            if (i > 0) const PDivider(indent: PSpace.gutter + 106),
            ProjectListTile(
              project: feed.items[i],
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      ProjectDetailPage(projectId: feed.items[i].id),
                ),
              ),
            ),
          ],
        ];
      }
    }

    return PScaffold(
      title: '검색',
      body: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (_submitted != null &&
              n.metrics.pixels > n.metrics.maxScrollExtent - 400) {
            ref
                .read(
                  feedProvider((category: null, query: _submitted)).notifier,
                )
                .loadMore();
          }
          return false;
        },
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [field, ...content],
        ),
      ),
    );
  }
}
