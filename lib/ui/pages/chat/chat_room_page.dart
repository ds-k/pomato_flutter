import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format.dart';
import '../../../data/models/chat.dart';
import '../../../data/models/project.dart';
import '../../../design/design.dart';
import '../../providers/providers.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../../widgets/project_widgets.dart';
import '../profile/user_profile_page.dart';
import '../project/project_detail_page.dart';

class ChatRoomPage extends ConsumerStatefulWidget {
  const ChatRoomPage({super.key, required this.roomId});
  final String roomId;

  @override
  ConsumerState<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends ConsumerState<ChatRoomPage> {
  final _input = TextEditingController();
  ChatRoomDetail? _room;
  Object? _error;
  List<ChatMessage> _messages = [];
  Timer? _poll;
  bool _polling = false;
  int _tempSeq = 0;

  /// 처음 불러온 메시지는 그대로, 이후 도착/전송한 메시지만 팝인 모션
  final _initialIds = <String>{};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _input.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = ref.read(chatRepositoryProvider);
    try {
      final (room, messages) = await (
        repo.room(widget.roomId),
        repo.messages(widget.roomId),
      ).wait;
      if (!mounted) return;
      setState(() {
        _room = room;
        _messages = messages;
        _initialIds.addAll(messages.map((m) => m.id));
        _error = null;
      });
      _poll?.cancel();
      _poll = Timer.periodic(const Duration(seconds: 3), (_) => _fetchNew());
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _reloadRoom() async {
    try {
      final room = await ref.read(chatRepositoryProvider).room(widget.roomId);
      if (mounted) setState(() => _room = room);
    } catch (_) {}
  }

  List<ChatMessage> get _confirmed =>
      _messages.where((m) => !m.pending && !m.failed).toList();
  List<ChatMessage> get _local =>
      _messages.where((m) => m.pending || m.failed).toList();

  Future<void> _fetchNew() async {
    if (_polling) return;
    _polling = true;
    try {
      final confirmed = _confirmed;
      final after = confirmed.isEmpty ? null : confirmed.last.createdAtIso;
      final fresh = await ref
          .read(chatRepositoryProvider)
          .messages(widget.roomId, after: after);
      if (!mounted || fresh.isEmpty) return;
      final known = _messages.map((m) => m.id).toSet();
      final added = fresh.where((m) => !known.contains(m.id)).toList();
      if (added.isEmpty) return;
      setState(() => _messages = [..._confirmed, ...added, ..._local]);
      if (added.any((m) => m.isSystem)) _reloadRoom();
    } catch (_) {
    } finally {
      _polling = false;
    }
  }

  Future<void> _send([ChatMessage? retry]) async {
    final text = retry?.content ?? _input.text.trim();
    if (text.isEmpty) return;
    if (retry == null) _input.clear();
    final temp = ChatMessage(
      id: retry?.id ?? 'temp-${_tempSeq++}',
      roomId: widget.roomId,
      senderId: ref.read(myIdProvider),
      content: text,
      createdAt: DateTime.now(),
      pending: true,
    );
    setState(
      () => _messages = [..._messages.where((m) => m.id != temp.id), temp],
    );
    try {
      final saved = await ref
          .read(chatRepositoryProvider)
          .send(widget.roomId, text);
      if (!mounted) return;
      setState(() {
        final rest = _messages
            .where((m) => m.id != temp.id && m.id != saved.id)
            .toList();
        _messages = [
          ...rest.where((m) => !m.pending && !m.failed),
          saved,
          ...rest.where((m) => m.pending || m.failed),
        ];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _messages = [
          for (final m in _messages)
            m.id == temp.id
                ? ChatMessage(
                    id: m.id,
                    roomId: m.roomId,
                    senderId: m.senderId,
                    content: m.content,
                    createdAt: m.createdAt,
                    failed: true,
                  )
                : m,
        ];
      });
    }
  }

  Future<void> _accept() async {
    final room = _room!;
    if (room.proposalId == null) return;
    final ok = await showPConfirm(
      context,
      title: '${room.partner.nickname}님을 선택할까요?',
      description: '선택하면 작업이 시작되고,\n다른 지원자는 미선택 처리돼요.',
      confirmLabel: '선택하기',
    );
    if (!ok) return;
    try {
      await ref
          .read(projectRepositoryProvider)
          .acceptProposal(room.proposalId!);
      invalidateProjectData(ref, projectId: room.project.id);
      await _reloadRoom();
      await _fetchNew();
    } catch (e) {
      if (mounted) showPToast(context, e.toString(), icon: Icons.error_rounded);
    }
  }

  @override
  Widget build(BuildContext context) {
    final room = _room;
    return PScaffold(
      title: room?.partner.nickname,
      actions: [
        if (room != null)
          PPressable(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => UserProfilePage(userId: room.partner.id),
              ),
            ),
            semanticLabel: '${room.partner.nickname} 프로필',
            child: PGlass(
              circle: true,
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(4),
              child: PAvatar(
                imageUrl: room.partner.profileImage,
                name: room.partner.nickname,
                size: 36,
              ),
            ),
          ),
      ],
      bottomBarHeight: 56,
      bottomBar: room == null
          ? null
          : _InputBar(controller: _input, onSend: () => _send()),
      body: _error != null
          ? PErrorState(error: _error!, onRetry: _load)
          : room == null
          ? const PLoading()
          // Builder: PScaffold 가 전달하는 바 여백(MediaQuery)을 읽기 위해
          : Builder(
              builder: (inner) => Stack(
                children: [
                  Positioned.fill(child: _buildMessages(inner, room)),
                  Positioned(
                    left: PSpace.gutter,
                    right: PSpace.gutter,
                    top: MediaQuery.paddingOf(inner).top + 4,
                    child: _ProjectHeader(room: room, onAccept: _accept),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildMessages(BuildContext context, ChatRoomDetail room) {
    final myId = ref.watch(myIdProvider);
    final msgs = _messages.reversed.toList();
    final insets = MediaQuery.paddingOf(context);
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: ListView.builder(
        reverse: true,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        // reverse 리스트: bottom 이 시작점. 상단엔 고정 헤더 높이만큼 더 띄운다.
        padding: EdgeInsets.fromLTRB(
          PSpace.gutter,
          insets.bottom,
          PSpace.gutter,
          insets.top + 84,
        ),
        itemCount: msgs.length,
        itemBuilder: (context, i) {
          final m = msgs[i];
          final older = i + 1 < msgs.length ? msgs[i + 1] : null;
          final newer = i > 0 ? msgs[i - 1] : null;
          final showDate =
              older == null || !_sameDay(older.createdAt, m.createdAt);
          final showTime =
              newer == null ||
              newer.senderId != m.senderId ||
              newer.createdAt.difference(m.createdAt).inMinutes >= 1;
          final firstOfGroup =
              older == null || older.senderId != m.senderId || showDate;
          final lastOfGroup = newer == null || newer.senderId != m.senderId;

          return Column(
            children: [
              if (showDate) _DateDivider(date: m.createdAt),
              if (m.isSystem)
                PEntrance(
                  enabled: !_initialIds.contains(m.id),
                  scale: 0.8,
                  child: _SystemMessage(message: m),
                )
              else
                PEntrance(
                  enabled:
                      !_initialIds.contains(m.id) && !m.id.startsWith('temp') ||
                      m.pending,
                  offset: 14,
                  scale: 0.85,
                  child: _Bubble(
                    message: m,
                    mine: m.senderId == myId,
                    showTime: showTime,
                    topGap: firstOfGroup ? 12 : 3,
                    tail: lastOfGroup,
                    partner: room.partner.nickname,
                    partnerImage: room.partner.profileImage,
                    showAvatar: lastOfGroup,
                    onRetry: m.failed ? () => _send(m) : null,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

class _ProjectHeader extends StatelessWidget {
  const _ProjectHeader({required this.room, required this.onAccept});
  final ChatRoomDetail room;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final pr = room.project;
    final canAccept =
        room.isClient &&
        pr.status == ProjectStatus.open &&
        room.proposalStatus == ProposalStatus.pending;
    return PPressable(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProjectDetailPage(projectId: pr.id)),
      ),
      haptic: false,
      pressedScale: 0.98,
      semanticLabel: '의뢰 보기: ${pr.title}',
      child: PGlass(
        borderRadius: BorderRadius.circular(PRadius.xl),
        padding: const EdgeInsets.fromLTRB(8, 8, 10, 8),
        child: Row(
          children: [
            CategoryThumb(pr.category, size: 44),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      PBadge(pr.status.label, tone: pr.status.tone),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          pr.title,
                          style: PTypo.subheadStrong.c(p.fg),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    room.proposalPrice != null
                        ? '제안 ${formatWon(room.proposalPrice!)} · 예산 ${formatWon(pr.budget)}'
                        : '예산 ${formatWon(pr.budget)}',
                    style: PTypo.caption.c(p.fgSecondary),
                  ),
                ],
              ),
            ),
            if (canAccept)
              PButton(
                label: '선택',
                size: PButtonSize.small,
                expand: false,
                onPressed: onAccept,
              ),
          ],
        ),
      ),
    );
  }
}

class _DateDivider extends StatelessWidget {
  const _DateDivider({required this.date});
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    const week = ['월', '화', '수', '목', '금', '토', '일'];
    final p = context.p;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: p.fill,
            borderRadius: BorderRadius.circular(PRadius.full),
          ),
          child: Text(
            '${date.month}월 ${date.day}일 ${week[date.weekday - 1]}요일',
            style: PTypo.caption.c(p.fgSecondary),
          ),
        ),
      ),
    );
  }
}

class _SystemMessage extends StatelessWidget {
  const _SystemMessage({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final c = message.content;
    final mood = c.contains('완료')
        ? PomatoMood.cheer
        : c.contains('수락')
        ? PomatoMood.love
        : PomatoMood.wink;
    // 포마토가 직접 알려주는 안내 카드 (플랫 + 엣지)
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          PMascot(size: 40, mood: mood),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.primarySoft,
                borderRadius: BorderRadius.circular(PRadius.lg),
                border: Border.all(
                  color: p.primary.withValues(alpha: 0.25),
                  width: 1.5,
                ),
                boxShadow: PEdge.shadow(
                  p.primary.withValues(alpha: 0.25),
                  depth: 3,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('포마토', style: PTypo.caption.c(p.fgBrand)),
                  const SizedBox(height: 3),
                  Text(c, style: PTypo.subhead.c(p.fg)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.mine,
    required this.showTime,
    required this.topGap,
    required this.tail,
    required this.partner,
    required this.showAvatar,
    this.partnerImage,
    this.onRetry,
  });

  final ChatMessage message;
  final bool mine;
  final bool showTime;
  final double topGap;
  final bool tail;
  final String partner;
  final String? partnerImage;
  final bool showAvatar;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.7;
    const r = Radius.circular(20);
    const small = Radius.circular(6);
    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: mine ? p.primary : p.fill,
        borderRadius: BorderRadius.only(
          topLeft: r,
          topRight: r,
          bottomLeft: !mine && tail ? small : r,
          bottomRight: mine && tail ? small : r,
        ),
      ),
      child: Text(
        message.content,
        style: PTypo.body.copyWith(
          color: mine ? Colors.white : p.fg,
          height: 1.4,
        ),
      ),
    );

    final Widget meta;
    if (message.failed) {
      meta = Semantics(
        button: true,
        label: '다시 보내기',
        child: GestureDetector(
          onTap: onRetry,
          child: Icon(Icons.error_rounded, color: p.danger, size: 20),
        ),
      );
    } else if (message.pending) {
      meta = SizedBox(
        width: 12,
        height: 12,
        child: CircularProgressIndicator(strokeWidth: 1.5, color: p.fgTertiary),
      );
    } else if (showTime) {
      meta = Text(
        formatTime(message.createdAt),
        style: PTypo.caption2.copyWith(
          color: p.fgTertiary,
          fontWeight: FontWeight.w500,
        ),
      );
    } else {
      meta = const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: topGap),
      child: Row(
        mainAxisAlignment: mine
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: mine
            ? [meta, const SizedBox(width: 6), bubble]
            : [
                SizedBox(
                  width: 32,
                  child: showAvatar
                      ? PAvatar(imageUrl: partnerImage, name: partner, size: 30)
                      : null,
                ),
                const SizedBox(width: 6),
                bubble,
                const SizedBox(width: 6),
                meta,
              ],
      ),
    );
  }
}

/// 떠 있는 유리 입력 캡슐
class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller, required this.onSend});
  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return PGlass(
      borderRadius: BorderRadius.circular(PRadius.xl),
      padding: const EdgeInsets.fromLTRB(18, 4, 5, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Material(
              type: MaterialType.transparency,
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                maxLength: 1000,
                style: PTypo.body.c(p.fg),
                cursorColor: p.primary,
                textInputAction: TextInputAction.newline,
                decoration: InputDecoration(
                  isDense: true,
                  counterText: '',
                  border: InputBorder.none,
                  hintText: '메시지 보내기',
                  hintStyle: PTypo.body.c(p.fgPlaceholder),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          ValueListenableBuilder(
            valueListenable: controller,
            builder: (_, value, _) {
              final enabled = value.text.trim().isNotEmpty;
              return Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: AnimatedOpacity(
                  duration: PMotion.fast,
                  opacity: enabled ? 1 : 0.4,
                  child: PGlassIconButton(
                    icon: Icons.arrow_upward_rounded,
                    tooltip: '보내기',
                    size: 40,
                    tinted: true,
                    onTap: enabled ? onSend : null,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
