import 'package:material_ui/material_ui.dart';

import '../glass.dart';
import '../tokens.dart';

/// 플로팅 바(탭바/액션바) 아래로 콘텐츠가 흐르도록 스크롤뷰에 줄 여백.
/// ListView 를 padding 없이 쓰면 MediaQuery padding 이 자동 적용되므로,
/// padding 을 직접 지정할 때만 사용한다.
abstract final class PInsets {
  static EdgeInsets of(BuildContext context) => MediaQuery.paddingOf(context);

  static EdgeInsets list(
    BuildContext context, {
    double h = 0,
    double top = 0,
    double bottom = 16,
  }) {
    final i = MediaQuery.paddingOf(context);
    return EdgeInsets.fromLTRB(h, i.top + top, h, i.bottom + bottom);
  }
}

/// iOS 26 화면 골격.
///
/// - 상단: 투명 내비게이션 바 + 떠 있는 유리 버튼(뒤로가기/액션) + 스크롤 엣지 페이드
/// - 본문: 바 아래까지 꽉 차게 그려지고, MediaQuery padding 으로 안전 여백을 전달
/// - 하단: [bottomBar] 가 있으면 떠 있는 유리 액션바로 표시
class PScaffold extends StatefulWidget {
  const PScaffold({
    super.key,
    required this.body,
    this.title,
    this.largeTitle = false,
    this.leading,
    this.actions = const [],
    this.bottomBar,
    this.bottomBarHeight = 64,
    this.background,
    this.showBack,
    this.onBack,
    this.closeIcon = false,
  });

  final Widget body;
  final String? title;

  /// true 면 작은 제목은 스크롤 후에만 나타난다 (본문에 [PLargeTitle] 배치)
  final bool largeTitle;
  final Widget? leading;
  final List<Widget> actions;
  final Widget? bottomBar;
  final double bottomBarHeight;
  final Color? background;
  final bool? showBack;
  final VoidCallback? onBack;
  final bool closeIcon;

  @override
  State<PScaffold> createState() => _PScaffoldState();
}

class _PScaffoldState extends State<PScaffold> {
  bool _scrolled = false;

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    final scrolled = n.metrics.pixels > (widget.largeTitle ? 36 : 2);
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final mq = MediaQuery.of(context);
    final bg = widget.background ?? p.bg;
    final canPop = widget.showBack ?? Navigator.of(context).canPop();
    final hasBar = widget.bottomBar != null;
    final keyboard = mq.viewInsets.bottom > 0;
    final barBottom = keyboard
        ? 8.0
        : (mq.padding.bottom > 0 ? mq.padding.bottom - 6 : PSpace.floatMargin);
    final bottomInset = hasBar ? widget.bottomBarHeight + barBottom : 0.0;
    final topH = mq.padding.top + PSpace.navBarHeight;

    final leading =
        widget.leading ??
        (canPop
            ? PGlassIconButton(
                icon: widget.closeIcon
                    ? Icons.close_rounded
                    : Icons.chevron_left_rounded,
                tooltip: widget.closeIcon ? '닫기' : '뒤로',
                onTap: widget.onBack ?? () => Navigator.of(context).maybePop(),
              )
            : null);

    final showTitle = widget.title != null && (!widget.largeTitle || _scrolled);

    return Scaffold(
      backgroundColor: bg,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: MediaQuery(
                data: mq.copyWith(
                  padding: mq.padding.copyWith(
                    top: topH,
                    bottom: hasBar ? bottomInset + 12 : mq.padding.bottom,
                  ),
                ),
                child: widget.body,
              ),
            ),
          ),
          // 스크롤 엣지 효과: 콘텐츠가 바 아래로 지나갈 때 부드럽게 사라진다
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: topH + 22,
            child: IgnorePointer(
              child: AnimatedOpacity(
                duration: PMotion.normal,
                opacity: _scrolled ? 1 : 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        bg,
                        bg.withValues(alpha: 0.97),
                        bg.withValues(alpha: 0),
                      ],
                      stops: const [0, 0.72, 1],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: mq.padding.top,
            height: PSpace.navBarHeight,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: NavigationToolbar(
                leading: leading,
                middle: AnimatedOpacity(
                  duration: PMotion.fast,
                  opacity: showTitle ? 1 : 0,
                  child: Text(
                    widget.title ?? '',
                    style: PTypo.headline.c(p.fg),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                trailing: widget.actions.isEmpty
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (var i = 0; i < widget.actions.length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            widget.actions[i],
                          ],
                        ],
                      ),
                middleSpacing: 12,
              ),
            ),
          ),
          if (hasBar) ...[
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: bottomInset + 24,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        bg.withValues(alpha: 0.9),
                        bg.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: PSpace.floatMargin,
              right: PSpace.floatMargin,
              bottom: barBottom,
              child: widget.bottomBar!,
            ),
          ],
        ],
      ),
    );
  }
}

/// 본문 상단의 큰 제목 (iOS Large Title)
class PLargeTitle extends StatelessWidget {
  const PLargeTitle(
    this.text, {
    super.key,
    this.trailing,
    this.leading,
    this.subtitle,
  });

  final String text;
  final String? subtitle;
  final Widget? trailing;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 8)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: PTypo.largeTitle.c(p.fg)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: PTypo.subhead.c(p.fgSecondary)),
                ],
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

class PTabItem {
  const PTabItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badge = 0,
  });
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int badge;
}

/// iOS 26 플로팅 탭바: 화면 위에 떠 있는 유리 캡슐 + 선택 렌즈 + 분리된 액션 버튼
class PFloatingTabBar extends StatelessWidget {
  const PFloatingTabBar({
    super.key,
    required this.items,
    required this.index,
    required this.onTap,
    this.action,
  });

  final List<PTabItem> items;
  final int index;
  final ValueChanged<int> onTap;

  /// 탭바 오른쪽에 떨어져 있는 원형 유리 버튼 (예: 의뢰하기)
  final Widget? action;

  static double heightWithInsets(BuildContext context) =>
      PSpace.tabBarHeight + PSpace.floatMargin + _bottom(context) + 8;

  static double _bottom(BuildContext context) {
    final b = MediaQuery.paddingOf(context).bottom;
    return b > 0 ? b - 6 : PSpace.floatMargin;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        PSpace.floatMargin + 4,
        0,
        PSpace.floatMargin + 4,
        _bottom(context),
      ),
      child: Row(
        children: [
          Expanded(
            child: PGlass(
              height: PSpace.tabBarHeight,
              padding: const EdgeInsets.all(4),
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = c.maxWidth / items.length;
                  return Stack(
                    children: [
                      // 선택 렌즈
                      AnimatedPositioned(
                        duration: PMotion.normal,
                        curve: PMotion.emphasized,
                        left: w * index,
                        width: w,
                        top: 0,
                        bottom: 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: p.isDark
                                ? Colors.white.withValues(alpha: 0.14)
                                : p.fill,
                            borderRadius: BorderRadius.circular(PRadius.full),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          for (var i = 0; i < items.length; i++)
                            Expanded(
                              child: _TabButton(
                                item: items[i],
                                selected: i == index,
                                onTap: () => onTap(i),
                              ),
                            ),
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          if (action != null) ...[const SizedBox(width: 10), action!],
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final PTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final color = selected ? p.primary : p.fg;
    return PPressable(
      onTap: onTap,
      selected: selected,
      semanticLabel: item.badge > 0
          ? '${item.label}, 새 메시지 ${item.badge}개'
          : item.label,
      pressedScale: 0.9,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              TweenAnimationBuilder<double>(
                key: ValueKey(selected),
                tween: Tween(begin: selected ? 0.6 : 1, end: 1),
                duration: selected
                    ? const Duration(milliseconds: 650)
                    : PMotion.fast,
                curve: selected ? Curves.elasticOut : Curves.easeOut,
                builder: (_, s, child) =>
                    Transform.scale(scale: s, child: child),
                child: Icon(
                  selected ? item.selectedIcon : item.icon,
                  size: 24,
                  color: color,
                ),
              ),
              if (item.badge > 0)
                Positioned(
                  right: -9,
                  top: -5,
                  child: Container(
                    constraints: const BoxConstraints(minWidth: 17),
                    height: 17,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: p.danger,
                      borderRadius: BorderRadius.circular(PRadius.full),
                    ),
                    child: Text(
                      item.badge > 99 ? '99+' : '${item.badge}',
                      style: PTypo.caption2.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                        height: 1,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            item.label,
            style: PTypo.caption2.copyWith(fontSize: 10, color: color),
          ),
        ],
      ),
    );
  }
}

/// 화면 하단에 떠 있는 유리 액션바 (상세 화면 CTA 등)
class PFloatingBar extends StatelessWidget {
  const PFloatingBar({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(6),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return PGlass(
      borderRadius: BorderRadius.circular(PRadius.full),
      padding: padding,
      child: child,
    );
  }
}

/// [PScaffold] 안에서 바(내비/탭/액션) 여백을 자동으로 반영하는 ListView.
/// (페이지의 context 는 PScaffold 바깥이라 직접 PInsets 를 읽으면 여백이 빠진다)
class PListView extends StatelessWidget {
  const PListView({
    super.key,
    required this.children,
    this.h = 0,
    this.top = 0,
    this.bottom = 16,
    this.physics,
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.manual,
  });

  final List<Widget> children;
  final double h;
  final double top;
  final double bottom;
  final ScrollPhysics? physics;
  final ScrollViewKeyboardDismissBehavior keyboardDismissBehavior;

  @override
  Widget build(BuildContext context) => ListView(
    padding: PInsets.list(context, h: h, top: top, bottom: bottom),
    physics: physics,
    keyboardDismissBehavior: keyboardDismissBehavior,
    children: children,
  );
}
