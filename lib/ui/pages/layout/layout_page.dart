import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../widgets/auth_guard.dart';
import '../chat/chat_list_page.dart';
import '../home/home_page.dart';
import '../my_work/my_work_page.dart';
import '../profile/profile_page.dart';
import '../project/project_detail_page.dart';
import '../project/project_form_page.dart';

/// 현재 선택된 하단 탭 (다른 화면에서 탭 전환할 때 사용)
class LayoutTab extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final layoutTabProvider = NotifierProvider<LayoutTab, int>(LayoutTab.new);

class LayoutPage extends ConsumerStatefulWidget {
  const LayoutPage({super.key});

  @override
  ConsumerState<LayoutPage> createState() => _LayoutPageState();
}

class _LayoutPageState extends ConsumerState<LayoutPage> {
  Timer? _unreadTimer;

  static const _pages = [
    HomePage(),
    MyWorkPage(),
    ChatListPage(),
    ProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _unreadTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) => ref.invalidate(unreadCountProvider),
    );
  }

  @override
  void dispose() {
    _unreadTimer?.cancel();
    super.dispose();
  }

  void _onTap(int index) {
    if (index == 2) {
      ref.invalidate(chatRoomsProvider);
      ref.invalidate(unreadCountProvider);
    }
    if (index == 1) {
      ref.invalidate(myProjectsProvider);
      ref.invalidate(myProposalsProvider);
    }
    ref.read(layoutTabProvider.notifier).select(index);
  }

  Future<void> _write() async {
    if (!await ensureLoggedIn(context, ref)) return;
    if (!mounted) return;
    final created = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const ProjectFormPage(),
      ),
    );
    if (created != null && mounted) {
      ref.invalidate(feedProvider);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ProjectDetailPage(projectId: created),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(layoutTabProvider);
    final unread = ref.watch(unreadCountProvider).value ?? 0;
    final mq = MediaQuery.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: MediaQuery(
              // 탭 화면의 스크롤 콘텐츠가 떠 있는 탭바 아래까지 흐르도록 하단 여백을 전달
              data: mq.copyWith(
                padding: mq.padding.copyWith(
                  bottom: PFloatingTabBar.heightWithInsets(context),
                ),
              ),
              child: IndexedStack(index: index, children: _pages),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: PFloatingTabBar(
              index: index,
              onTap: _onTap,
              items: [
                const PTabItem(
                  label: '홈',
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                ),
                const PTabItem(
                  label: '내 작업',
                  icon: Icons.work_outline_rounded,
                  selectedIcon: Icons.work_rounded,
                ),
                PTabItem(
                  label: '채팅',
                  icon: Icons.chat_bubble_outline_rounded,
                  selectedIcon: Icons.chat_bubble_rounded,
                  badge: unread,
                ),
                const PTabItem(
                  label: '나의 포마토',
                  icon: Icons.person_outline_rounded,
                  selectedIcon: Icons.person_rounded,
                ),
              ],
              action: PGlassIconButton(
                icon: Icons.add_rounded,
                tooltip: '의뢰하기',
                size: PSpace.tabBarHeight,
                tinted: true,
                onTap: _write,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
