import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../design/design.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../chat/chat_list_page.dart';
import '../home/home_page.dart';
import '../my_work/my_work_page.dart';
import '../profile/profile_page.dart';

/// 현재 선택된 하단 탭 (다른 화면에서 탭 전환할 때 사용)
final layoutTabProvider = StateProvider<int>((ref) => 0);

class LayoutPage extends ConsumerStatefulWidget {
  const LayoutPage({super.key});

  @override
  ConsumerState<LayoutPage> createState() => _LayoutPageState();
}

class _LayoutPageState extends ConsumerState<LayoutPage> {
  Timer? _unreadTimer;

  static const _pages = [HomePage(), MyWorkPage(), ChatListPage(), ProfilePage()];

  @override
  void initState() {
    super.initState();
    _unreadTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      ref.invalidate(unreadCountProvider);
    });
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
    ref.read(layoutTabProvider.notifier).state = index;
  }

  @override
  Widget build(BuildContext context) {
    final index = ref.watch(layoutTabProvider);
    final unread = ref.watch(unreadCountProvider).valueOrNull ?? 0;

    return Scaffold(
      body: IndexedStack(index: index, children: _pages),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: PColors.bgLayerDefault,
          border: Border(top: BorderSide(color: PColors.strokeDivider)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 56,
            child: Row(
              children: [
                _NavItem(label: '홈', svg: 'home', selected: index == 0, onTap: () => _onTap(0)),
                _NavItem(label: '내 작업', icon: Icons.assignment_outlined, selectedIcon: Icons.assignment_rounded, selected: index == 1, onTap: () => _onTap(1)),
                _NavItem(label: '채팅', svg: 'chat', selected: index == 2, badge: unread, onTap: () => _onTap(2)),
                _NavItem(label: '나의 포마토', svg: 'profile', selected: index == 3, onTap: () => _onTap(3)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.selected,
    required this.onTap,
    this.svg,
    this.icon,
    this.selectedIcon,
    this.badge = 0,
  });

  final String label;
  final String? svg;
  final IconData? icon;
  final IconData? selectedIcon;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? PColors.fgNeutral : PColors.fgPlaceholder;
    final iconWidget = svg != null
        ? SvgPicture.asset(
            'assets/icons/bn_icons/$svg.svg',
            width: 24,
            height: 24,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
          )
        : Icon(selected ? selectedIcon : icon, size: 24, color: color);

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: badge > 0 ? '$label, 안 읽은 메시지 $badge개' : label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  iconWidget,
                  if (badge > 0)
                    Positioned(
                      right: -8,
                      top: -4,
                      child: Container(
                        constraints: const BoxConstraints(minWidth: 16),
                        height: 16,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: PColors.primary,
                          borderRadius: BorderRadius.circular(PRadius.full),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          badge > 99 ? '99+' : '$badge',
                          style: PTypo.caption2.copyWith(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700, height: 1),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: PTypo.caption2.copyWith(
                  fontSize: 11,
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
