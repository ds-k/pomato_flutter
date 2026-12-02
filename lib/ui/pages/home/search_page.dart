import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/design.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../widgets/auth_guard.dart';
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
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Container(
          height: 40,
          margin: const EdgeInsets.only(right: PSpace.gutter),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: PColors.bgLayerFill,
            borderRadius: BorderRadius.circular(PRadius.r8),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, size: 20, color: PColors.fgNeutralMuted),
              const SizedBox(width: 6),
              Expanded(
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  onSubmitted: _search,
                  style: PTypo.body1,
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: '어떤 도움이 필요하세요?',
                    hintStyle: PTypo.body1.copyWith(color: PColors.fgPlaceholder),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      body: _submitted == null ? _buildSuggestions() : _Results(query: _submitted!),
    );
  }

  Widget _buildSuggestions() {
    return Padding(
      padding: const EdgeInsets.all(PSpace.gutter),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('추천 검색어', style: PTypo.label2),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final s in _suggestions) PChip(label: s, onTap: () => _search(s))],
          ),
        ],
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.query});
  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = (category: null, query: query);
    final feed = ref.watch(feedProvider(key));
    if (!feed.initialized && feed.loading) return const PLoading();
    if (feed.error != null && feed.items.isEmpty) {
      return ErrorRetryView(error: feed.error!, onRetry: () => ref.read(feedProvider(key).notifier).refresh());
    }
    if (feed.items.isEmpty) {
      return PEmptyState(
        icon: Icons.search_off_rounded,
        title: "'$query' 검색 결과가 없어요",
        description: '다른 검색어로 찾아보세요',
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.pixels > n.metrics.maxScrollExtent - 400) {
          ref.read(feedProvider(key).notifier).loadMore();
        }
        return false;
      },
      child: ListView.separated(
        itemCount: feed.items.length,
        separatorBuilder: (_, __) => const ListDivider(),
        itemBuilder: (context, i) => ProjectListTile(
          project: feed.items[i],
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => ProjectDetailPage(projectId: feed.items[i].id)),
          ),
        ),
      ),
    );
  }
}
