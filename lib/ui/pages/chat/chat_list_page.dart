import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../data/models/chat.dart';
import '../../../design/design.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../../widgets/auth_guard.dart';
import '../../widgets/project_widgets.dart';
import 'chat_room_page.dart';

class ChatListPage extends ConsumerStatefulWidget {
  const ChatListPage({super.key});

  @override
  ConsumerState<ChatListPage> createState() => _ChatListPageState();
}

class _ChatListPageState extends ConsumerState<ChatListPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (ref.read(sessionProvider).isLoggedIn) ref.invalidate(chatRoomsProvider);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = ref.watch(sessionProvider.select((s) => s.isLoggedIn));
    final async = ref.watch(chatRoomsProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: PSpace.gutter,
        title: Text('채팅', style: PTypo.title3),
      ),
      body: Column(
        children: [
          const Divider(),
          Expanded(
            child: !loggedIn
                ? const LoginRequiredView(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: '로그인하고 채팅을 시작해보세요',
                    description: '의뢰인·프리랜서와 바로 대화할 수 있어요',
                  )
                : async.when(
                    skipLoadingOnRefresh: true,
                    skipLoadingOnReload: true,
                    loading: () => const PLoading(),
                    error: (e, _) => ErrorRetryView(error: e, onRetry: () => ref.invalidate(chatRoomsProvider)),
                    data: (rooms) => RefreshIndicator(
                      color: PColors.primary,
                      onRefresh: () => ref.refresh(chatRoomsProvider.future),
                      child: rooms.isEmpty
                          ? ListView(children: const [
                              PEmptyState(
                                icon: Icons.chat_bubble_outline_rounded,
                                title: '아직 채팅이 없어요',
                                description: '의뢰에 지원하거나 문의하면\n여기에서 대화할 수 있어요',
                              ),
                            ])
                          : ListView.separated(
                              itemCount: rooms.length,
                              separatorBuilder: (_, __) => const ListDivider(),
                              itemBuilder: (context, i) => _RoomTile(room: rooms[i]),
                            ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _RoomTile extends ConsumerWidget {
  const _RoomTile({required this.room});
  final ChatRoomSummary room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final last = room.lastMessage;
    final preview = last == null ? '대화를 시작해보세요' : last.content.replaceAll('\n', ' ');
    return InkWell(
      onTap: () async {
        await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ChatRoomPage(roomId: room.id)));
        ref.invalidate(chatRoomsProvider);
        ref.invalidate(unreadCountProvider);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: PSpace.gutter, vertical: 14),
        child: Row(
          children: [
            PAvatar(imageUrl: room.partner.profileImage, name: room.partner.nickname, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(room.partner.nickname, style: PTypo.label1, overflow: TextOverflow.ellipsis),
                      ),
                      const SizedBox(width: 6),
                      Text(timeAgo(room.lastMessageAt), style: PTypo.caption2),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    room.project.title,
                    style: PTypo.caption1.copyWith(color: PColors.fgNeutralMuted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    preview,
                    style: PTypo.body2.copyWith(
                      color: room.unreadCount > 0 ? PColors.fgNeutral : PColors.fgNeutralSubtle,
                      fontWeight: room.unreadCount > 0 ? FontWeight.w600 : FontWeight.w400,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                CategoryThumb(room.project.category, size: 40),
                if (room.unreadCount > 0) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: PColors.primary, borderRadius: BorderRadius.circular(PRadius.full)),
                    child: Text(
                      '${room.unreadCount}',
                      style: PTypo.caption2.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
