import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
      if (ref.read(sessionProvider).isLoggedIn) {
        ref.invalidate(chatRoomsProvider);
      }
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

    Widget content(List<Widget> children) => ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [const PLargeTitle('채팅'), ...children],
    );

    return PScaffold(
      title: '채팅',
      largeTitle: true,
      showBack: false,
      body: !loggedIn
          ? content(const [
              LoginRequiredView(
                icon: Icons.chat_bubble_rounded,
                title: '로그인하고 채팅을 시작해보세요',
                description: '의뢰인·프리랜서와 바로 대화할 수 있어요',
              ),
            ])
          : RefreshIndicator.adaptive(
              edgeOffset: MediaQuery.paddingOf(context).top,
              onRefresh: () => ref.refresh(chatRoomsProvider.future),
              child: async.when(
                skipLoadingOnRefresh: true,
                skipLoadingOnReload: true,
                loading: () =>
                    content(const [SizedBox(height: 80), PLoading()]),
                error: (e, _) => content([
                  PErrorState(
                    error: e,
                    onRetry: () => ref.invalidate(chatRoomsProvider),
                  ),
                ]),
                data: (rooms) => rooms.isEmpty
                    ? content(const [
                        PEmptyState(
                          icon: Icons.chat_bubble_rounded,
                          title: '아직 조용하네요',
                          mood: PomatoMood.sleepy,
                          pose: PomatoPose.rest,
                          description:
                              '의뢰에 지원하거나 문의하면 대화가 시작돼요.\n포마토는 여기서 기다리고 있을게요',
                        ),
                      ])
                    : content([
                        for (var i = 0; i < rooms.length; i++) ...[
                          if (i > 0) const PDivider(indent: 80),
                          PEntrance(
                            index: i,
                            child: _RoomTile(room: rooms[i]),
                          ),
                        ],
                      ]),
              ),
            ),
    );
  }
}

class _RoomTile extends ConsumerWidget {
  const _RoomTile({required this.room});
  final ChatRoomSummary room;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.p;
    final last = room.lastMessage;
    final preview = last == null
        ? '대화를 시작해보세요'
        : last.content.replaceAll('\n', ' ');
    final unread = room.unreadCount > 0;
    return PPressable(
      haptic: false,
      pressedScale: 0.98,
      semanticLabel:
          '${room.partner.nickname}, ${room.project.title}${unread ? ', 안 읽은 메시지 ${room.unreadCount}개' : ''}',
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ChatRoomPage(roomId: room.id)),
        );
        ref.invalidate(chatRoomsProvider);
        ref.invalidate(unreadCountProvider);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PSpace.gutter,
          vertical: 12,
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                PAvatar(
                  imageUrl: room.partner.profileImage,
                  name: room.partner.nickname,
                  size: 52,
                ),
                Positioned(
                  right: -4,
                  bottom: -4,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: p.bg,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: CategoryThumb(room.project.category, size: 22),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          room.partner.nickname,
                          style: PTypo.headline.c(p.fg),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          room.project.title,
                          style: PTypo.caption.c(p.fgTertiary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        timeAgo(room.lastMessageAt),
                        style: PTypo.caption.c(
                          unread ? p.primary : p.fgTertiary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          preview,
                          style: (unread ? PTypo.subheadStrong : PTypo.subhead)
                              .c(unread ? p.fg : p.fgSecondary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (unread) ...[
                        const SizedBox(width: 8),
                        Container(
                          constraints: const BoxConstraints(minWidth: 22),
                          height: 22,
                          padding: const EdgeInsets.symmetric(horizontal: 7),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: p.primary,
                            borderRadius: BorderRadius.circular(PRadius.full),
                          ),
                          child: Text(
                            '${room.unreadCount}',
                            style: PTypo.caption2.c(Colors.white),
                          ),
                        ),
                      ],
                    ],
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
