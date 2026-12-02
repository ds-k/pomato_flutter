import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format.dart';
import '../../../data/models/chat.dart';
import '../../../data/models/project.dart';
import '../../../design/design.dart';
import '../../providers/providers.dart';
import '../../viewmodels/project_viewmodels.dart';
import '../../viewmodels/session_viewmodel.dart';
import '../../widgets/auth_guard.dart';
import '../../widgets/project_widgets.dart';
import '../project/project_detail_page.dart';
import '../profile/user_profile_page.dart';

class ChatRoomPage extends ConsumerStatefulWidget {
  const ChatRoomPage({super.key, required this.roomId});
  final String roomId;

  @override
  ConsumerState<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends ConsumerState<ChatRoomPage> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  ChatRoomDetail? _room;
  Object? _error;
  List<ChatMessage> _messages = [];
  Timer? _poll;
  bool _polling = false;
  int _tempSeq = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = ref.read(chatRepositoryProvider);
    try {
      final results = await Future.wait([repo.room(widget.roomId), repo.messages(widget.roomId)]);
      if (!mounted) return;
      setState(() {
        _room = results[0] as ChatRoomDetail;
        _messages = results[1] as List<ChatMessage>;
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

  Future<void> _fetchNew() async {
    if (_polling) return;
    _polling = true;
    try {
      final confirmed = _messages.where((m) => !m.pending && !m.failed);
      final after = confirmed.isEmpty ? null : confirmed.last.createdAtIso;
      final fresh = await ref.read(chatRepositoryProvider).messages(widget.roomId, after: after);
      if (!mounted || fresh.isEmpty) return;
      final known = _messages.map((m) => m.id).toSet();
      final added = fresh.where((m) => !known.contains(m.id)).toList();
      if (added.isEmpty) return;
      setState(() {
        final pending = _messages.where((m) => m.pending || m.failed).toList();
        _messages = [..._messages.where((m) => !m.pending && !m.failed), ...added, ...pending];
      });
      // 시스템 메시지(수락/완료)가 오면 상단 의뢰 상태 갱신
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
    final myId = ref.read(myIdProvider);
    final temp = ChatMessage(
      id: retry?.id ?? 'temp-${_tempSeq++}',
      roomId: widget.roomId,
      senderId: myId,
      content: text,
      createdAt: DateTime.now(),
      pending: true,
    );
    setState(() {
      _messages = [..._messages.where((m) => m.id != temp.id), temp];
    });
    try {
      final saved = await ref.read(chatRepositoryProvider).send(widget.roomId, text);
      if (!mounted) return;
      setState(() {
        final withoutTemp = _messages.where((m) => m.id != temp.id && m.id != saved.id).toList();
        final confirmed = withoutTemp.where((m) => !m.pending && !m.failed).toList();
        final rest = withoutTemp.where((m) => m.pending || m.failed).toList();
        _messages = [...confirmed, saved, ...rest];
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _messages = [
          for (final m in _messages)
            if (m.id == temp.id)
              ChatMessage(id: m.id, roomId: m.roomId, senderId: m.senderId, content: m.content, createdAt: m.createdAt, failed: true)
            else
              m,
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
      description: '선택하면 작업이 시작되고, 다른 지원자는 미선택 처리돼요.',
      confirmLabel: '선택하기',
    );
    if (!ok) return;
    try {
      await ref.read(projectRepositoryProvider).acceptProposal(room.proposalId!);
      invalidateProjectData(ref, projectId: room.project.id);
      await _reloadRoom();
      await _fetchNew();
    } catch (e) {
      if (mounted) showPToast(context, e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final room = _room;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: room == null
            ? null
            : GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => UserProfilePage(userId: room.partner.id)),
                ),
                child: Column(
                  children: [
                    Text(room.partner.nickname, style: PTypo.subtitle2),
                    Text(room.isClient ? '지원자' : '의뢰인', style: PTypo.caption2),
                  ],
                ),
              ),
      ),
      body: _error != null
          ? ErrorRetryView(error: _error!, onRetry: _load)
          : room == null
              ? const PLoading()
              : Column(
                  children: [
                    _ProjectHeader(room: room, onAccept: _accept),
                    Expanded(child: _buildMessages()),
                    _InputBar(controller: _input, onSend: _send),
                  ],
                ),
    );
  }

  Widget _buildMessages() {
    final myId = ref.watch(myIdProvider);
    final msgs = _messages.reversed.toList();
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: ListView.builder(
        controller: _scroll,
        reverse: true,
        padding: const EdgeInsets.fromLTRB(PSpace.gutter, 12, PSpace.gutter, 12),
        itemCount: msgs.length,
        itemBuilder: (context, i) {
          final m = msgs[i];
          final older = i + 1 < msgs.length ? msgs[i + 1] : null;
          final newer = i > 0 ? msgs[i - 1] : null;
          final showDate = older == null || !_sameDay(older.createdAt, m.createdAt);
          final showTime = newer == null ||
              newer.senderId != m.senderId ||
              newer.createdAt.difference(m.createdAt).inMinutes >= 1;
          final firstOfGroup = older == null || older.senderId != m.senderId || showDate;

          return Column(
            children: [
              if (showDate) _DateDivider(date: m.createdAt),
              if (m.isSystem)
                _SystemMessage(message: m)
              else
                _Bubble(
                  message: m,
                  mine: m.senderId == myId,
                  showTime: showTime,
                  topGap: firstOfGroup ? 12 : 4,
                  partner: _room!.partner.nickname,
                  partnerImage: _room!.partner.profileImage,
                  showAvatar: firstOfGroup,
                  onRetry: m.failed ? () => _send(m) : null,
                ),
            ],
          );
        },
      ),
    );
  }

  bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;
}

class _ProjectHeader extends StatelessWidget {
  const _ProjectHeader({required this.room, required this.onAccept});
  final ChatRoomDetail room;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final p = room.project;
    final canAccept = room.isClient && p.status == ProjectStatus.open && room.proposalStatus == ProposalStatus.pending;
    return Material(
      color: PColors.bgLayerDefault,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => ProjectDetailPage(projectId: p.id)),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: PSpace.gutter, vertical: 10),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: PColors.strokeDivider),
              bottom: BorderSide(color: PColors.strokeDivider),
            ),
          ),
          child: Row(
            children: [
              CategoryThumb(p.category, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      PBadge(p.status.label, tone: p.status.tone),
                      const SizedBox(width: 6),
                      Expanded(child: Text(p.title, style: PTypo.label2, maxLines: 1, overflow: TextOverflow.ellipsis)),
                    ]),
                    const SizedBox(height: 2),
                    Text(
                      room.proposalPrice != null ? '제안 ${formatWon(room.proposalPrice!)} · 예산 ${formatWon(p.budget)}' : '예산 ${formatWon(p.budget)}',
                      style: PTypo.caption1,
                    ),
                  ],
                ),
              ),
              if (canAccept) PButton(label: '선택하기', size: PButtonSize.small, expand: false, onPressed: onAccept),
            ],
          ),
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Center(
        child: Text(
          '${date.year}년 ${date.month}월 ${date.day}일 ${week[date.weekday - 1]}요일',
          style: PTypo.caption2,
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
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      padding: const EdgeInsets.all(14),
      width: double.infinity,
      decoration: BoxDecoration(
        color: PColors.primaryLow,
        borderRadius: BorderRadius.circular(PRadius.r12),
      ),
      child: Text(message.content, style: PTypo.body2.copyWith(color: PColors.fgNeutralSubtle)),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    required this.mine,
    required this.showTime,
    required this.topGap,
    required this.partner,
    required this.showAvatar,
    this.partnerImage,
    this.onRetry,
  });

  final ChatMessage message;
  final bool mine;
  final bool showTime;
  final double topGap;
  final String partner;
  final String? partnerImage;
  final bool showAvatar;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.of(context).size.width * 0.68;
    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(
        color: mine ? PColors.primary : PColors.bgLayerFill,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(
        message.content,
        style: PTypo.body1.copyWith(color: mine ? Colors.white : PColors.fgNeutral, height: 1.4),
      ),
    );

    Widget meta;
    if (message.failed) {
      meta = GestureDetector(
        onTap: onRetry,
        child: const Icon(Icons.error_outline_rounded, color: PColors.danger, size: 18),
      );
    } else if (message.pending) {
      meta = const SizedBox(
        width: 12,
        height: 12,
        child: CircularProgressIndicator(strokeWidth: 1.5, color: PColors.fgPlaceholder),
      );
    } else if (showTime) {
      meta = Text(formatTime(message.createdAt), style: PTypo.caption2.copyWith(fontSize: 11));
    } else {
      meta = const SizedBox.shrink();
    }

    return Padding(
      padding: EdgeInsets.only(top: topGap),
      child: Row(
        mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: mine
            ? [meta, const SizedBox(width: 6), bubble]
            : [
                SizedBox(
                  width: 36,
                  child: showAvatar ? PAvatar(imageUrl: partnerImage, name: partner, size: 32) : null,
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

class _InputBar extends StatefulWidget {
  const _InputBar({required this.controller, required this.onSend});
  final TextEditingController controller;
  final Future<void> Function([ChatMessage?]) onSend;

  @override
  State<_InputBar> createState() => _InputBarState();
}

class _InputBarState extends State<_InputBar> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: PColors.bgLayerDefault,
        border: Border(top: BorderSide(color: PColors.strokeDivider)),
      ),
      padding: const EdgeInsets.fromLTRB(PSpace.gutter, 8, 8, 8),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: PColors.bgLayerFill,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextField(
                  controller: widget.controller,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 1000,
                  onChanged: (_) => setState(() {}),
                  style: PTypo.body1,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    isDense: true,
                    counterText: '',
                    border: InputBorder.none,
                    hintText: '메시지 보내기',
                    hintStyle: PTypo.body1.copyWith(color: PColors.fgPlaceholder),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            ValueListenableBuilder(
              valueListenable: widget.controller,
              builder: (_, value, __) {
                final enabled = value.text.trim().isNotEmpty;
                return IconButton(
                  tooltip: '보내기',
                  onPressed: enabled ? () => widget.onSend() : null,
                  icon: Icon(
                    Icons.send_rounded,
                    color: enabled ? PColors.primary : PColors.fgDisabled,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
