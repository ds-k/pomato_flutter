import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../widgets/project_widgets.dart';
import '../project/project_detail_page.dart';

class LikedProjectsPage extends ConsumerWidget {
  const LikedProjectsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(myProjectsProvider('liked'));
    return PScaffold(
      title: '관심 목록',
      largeTitle: true,
      body: async.when(
        loading: () => const PLoading(),
        error: (e, _) => PErrorState(
          error: e,
          onRetry: () => ref.invalidate(myProjectsProvider('liked')),
        ),
        data: (items) => ListView(
          children: [
            const PLargeTitle('관심 목록'),
            if (items.isEmpty)
              const PEmptyState(
                icon: Icons.favorite_border_rounded,
                title: '관심 의뢰가 없어요',
                mood: PomatoMood.love,
                description: '의뢰 상세에서 하트를 눌러 저장해보세요',
              )
            else
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const PDivider(indent: PSpace.gutter + 106),
                ProjectListTile(
                  project: items[i],
                  onTap: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ProjectDetailPage(projectId: items[i].id),
                      ),
                    );
                    ref.invalidate(myProjectsProvider('liked'));
                  },
                ),
              ],
          ],
        ),
      ),
    );
  }
}
