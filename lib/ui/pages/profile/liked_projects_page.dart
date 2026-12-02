import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/design.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../widgets/auth_guard.dart';
import '../../widgets/project_widgets.dart';
import '../project/project_detail_page.dart';

class LikedProjectsPage extends ConsumerWidget {
  const LikedProjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myProjectsProvider('liked'));
    return Scaffold(
      appBar: AppBar(
        title: const Text('관심 목록'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: async.when(
        loading: () => const PLoading(),
        error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(myProjectsProvider('liked'))),
        data: (items) => items.isEmpty
            ? const PEmptyState(
                icon: Icons.favorite_border_rounded,
                title: '관심 의뢰가 없어요',
                description: '의뢰 상세에서 하트를 눌러 저장해보세요',
              )
            : ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, __) => const ListDivider(),
                itemBuilder: (context, i) => ProjectListTile(
                  project: items[i],
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ProjectDetailPage(projectId: items[i].id)),
                    );
                    ref.invalidate(myProjectsProvider('liked'));
                  },
                ),
              ),
      ),
    );
  }
}
