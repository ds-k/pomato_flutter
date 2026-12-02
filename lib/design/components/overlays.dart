import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../tokens.dart';
import 'buttons.dart';
import '../mascot.dart';

OverlayEntry? _toastEntry;
Timer? _toastTimer;

/// 상단에서 내려오는 유리 캡슐 토스트 (iOS 시스템 알림 스타일)
void showPToast(BuildContext context, String message, {IconData? icon}) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  _toastTimer?.cancel();
  _toastEntry?.remove();
  final key = GlobalKey<_ToastState>();
  final entry = OverlayEntry(
    builder: (_) => _Toast(key: key, message: message, icon: icon),
  );
  _toastEntry = entry;
  overlay.insert(entry);
  _toastTimer = Timer(const Duration(milliseconds: 2300), () async {
    await key.currentState?.hide();
    if (_toastEntry == entry) {
      entry.remove();
      _toastEntry = null;
    }
  });
}

class _Toast extends StatefulWidget {
  const _Toast({super.key, required this.message, this.icon});
  final String message;
  final IconData? icon;

  @override
  State<_Toast> createState() => _ToastState();
}

class _ToastState extends State<_Toast> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: PMotion.slow)
    ..forward();

  Future<void> hide() async {
    if (mounted) await _c.reverse();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final top = MediaQuery.paddingOf(context).top + 8;
    final anim = CurvedAnimation(
      parent: _c,
      curve: PMotion.emphasized,
      reverseCurve: Curves.easeIn,
    );
    return Positioned(
      top: top,
      left: 24,
      right: 24,
      child: IgnorePointer(
        child: FadeTransition(
          opacity: _c,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, -0.8),
              end: Offset.zero,
            ).animate(anim),
            child: ScaleTransition(
              scale: Tween(begin: 0.9, end: 1.0).animate(anim),
              child: Center(
                child: Semantics(
                  liveRegion: true,
                  child: PGlass(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 13,
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.icon ?? Icons.check_circle_rounded,
                            size: 18,
                            color: p.primary,
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              widget.message,
                              style: PTypo.subheadStrong.c(p.fg),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 유리 알림 다이얼로그
Future<bool> showPConfirm(
  BuildContext context, {
  required String title,
  String? description,
  String confirmLabel = '확인',
  String cancelLabel = '취소',
  bool destructive = false,
}) async {
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: cancelLabel,
    barrierColor: Colors.black.withValues(alpha: 0.25),
    transitionDuration: PMotion.normal,
    pageBuilder: (ctx, _, _) {
      final p = ctx.p;
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 36),
          child: PGlass(
            borderRadius: BorderRadius.circular(PRadius.sheet),
            blurSigma: 30,
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 18),
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: PTypo.headline.c(p.fg),
                    textAlign: TextAlign.center,
                  ),
                  if (description != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      description,
                      style: PTypo.subhead.c(p.fgSecondary),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: PButton(
                          label: cancelLabel,
                          size: PButtonSize.medium,
                          variant: PButtonVariant.secondary,
                          onPressed: () => Navigator.pop(ctx, false),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: PButton(
                          label: confirmLabel,
                          size: PButtonSize.medium,
                          variant: destructive
                              ? PButtonVariant.destructive
                              : PButtonVariant.primary,
                          onPressed: () => Navigator.pop(ctx, true),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (_, a, _, child) {
      final curved = CurvedAnimation(
        parent: a,
        curve: PMotion.emphasized,
        reverseCurve: Curves.easeIn,
      );
      return FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(begin: 1.12, end: 1.0).animate(curved),
          child: child,
        ),
      );
    },
  );
  return result ?? false;
}

/// iOS 26 플로팅 유리 시트 — 화면 가장자리에서 살짝 떨어져 떠 있다
/// [peek] 를 주면 포마토가 시트 윗가장자리를 두 손으로 붙잡고 빼꼼 내다본다.
Future<T?> showPSheet<T>(
  BuildContext context, {
  String? title,
  required WidgetBuilder builder,
  PomatoMood? peek,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    elevation: 0,
    barrierColor: Colors.black.withValues(alpha: 0.2),
    builder: (ctx) {
      final p = ctx.p;
      final mq = MediaQuery.of(ctx);
      final bottom = mq.viewInsets.bottom > 0
          ? mq.viewInsets.bottom + 8
          : (mq.padding.bottom > 0 ? mq.padding.bottom - 4 : 8.0);
      return Padding(
        padding: EdgeInsets.fromLTRB(8, peek == null ? 0 : 72, 8, bottom),
        child: _PeekWrap(
          mood: peek,
          child: PGlass(
            borderRadius: BorderRadius.circular(PRadius.sheet + 4),
            blurSigma: 30,
            style: PGlassStyle.regular,
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 5,
                      margin: const EdgeInsets.only(top: 8, bottom: 4),
                      decoration: BoxDecoration(
                        color: p.fgTertiary,
                        borderRadius: BorderRadius.circular(PRadius.full),
                      ),
                    ),
                  ),
                  if (title != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 14, 24, 4),
                      child: Text(title, style: PTypo.title2.c(p.fg)),
                    ),
                  Flexible(child: builder(ctx)),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class PActionItem {
  const PActionItem(
    this.label,
    this.onTap, {
    this.destructive = false,
    this.icon,
  });
  final String label;
  final VoidCallback onTap;
  final bool destructive;
  final IconData? icon;
}

/// 더보기 메뉴 (유리 액션 시트)
Future<void> showPActionSheet(BuildContext context, List<PActionItem> items) {
  return showPSheet(
    context,
    builder: (ctx) {
      final p = ctx.p;
      return Padding(
        padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in items)
              InkWell(
                borderRadius: BorderRadius.circular(PRadius.lg),
                onTap: () {
                  Navigator.pop(ctx);
                  item.onTap();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 15,
                  ),
                  child: Row(
                    children: [
                      if (item.icon != null) ...[
                        Icon(
                          item.icon,
                          size: 22,
                          color: item.destructive ? p.danger : p.fg,
                        ),
                        const SizedBox(width: 12),
                      ],
                      Text(
                        item.label,
                        style: PTypo.body.copyWith(
                          color: item.destructive ? p.danger : p.fg,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );
}

class _PeekWrap extends StatelessWidget {
  const _PeekWrap({required this.mood, required this.child});
  final PomatoMood? mood;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (mood == null) return child;
    const size = 84.0;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          right: 34,
          top: -size * 0.875,
          // 손 아래(시트 뒤)는 잘라낸다
          child: ClipRect(
            child: Align(
              alignment: Alignment.topCenter,
              heightFactor: 0.94,
              child: PMascot(
                size: size,
                pose: PomatoPose.peek,
                mood: mood!,
                animate: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
