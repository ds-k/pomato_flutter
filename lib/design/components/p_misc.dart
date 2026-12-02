import 'package:flutter/material.dart';
import '../tokens.dart';

/// 프로필 아바타. 이미지가 없으면 닉네임 기반 컬러 + 이니셜
class PAvatar extends StatelessWidget {
  const PAvatar({super.key, this.imageUrl, this.name, this.size = 40});

  final String? imageUrl;
  final String? name;
  final double size;

  static const _palette = [
    (PScale.orange50, PScale.orange500),
    (PScale.green50, PScale.green500),
    (PScale.blue50, PScale.blue500),
    (PScale.purple50, PScale.purple500),
    (PScale.pink50, PScale.pink500),
    (PScale.yellow50, Color(0xFFB87A00)),
  ];

  @override
  Widget build(BuildContext context) {
    final n = (name ?? '').trim();
    final idx = n.isEmpty ? 0 : n.codeUnits.fold<int>(0, (a, b) => a + b) % _palette.length;
    final (bg, fg) = _palette[idx];
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Text(
        n.isEmpty ? '?' : n.characters.first,
        style: PTypo.label1.copyWith(color: fg, fontSize: size * 0.4, fontWeight: FontWeight.w700),
      ),
    );
    final url = imageUrl;
    if (url == null || url.isEmpty || !url.startsWith('http')) return fallback;
    return ClipOval(
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(color: PColors.bgLayerFill),
        child: Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => fallback,
        ),
      ),
    );
  }
}

/// 섹션 사이 두꺼운 회색 구분 (당근 스타일)
class PSectionDivider extends StatelessWidget {
  const PSectionDivider({super.key});

  @override
  Widget build(BuildContext context) =>
      Container(height: 8, color: PColors.bgLayerBasement);
}

/// 빈 화면/에러 상태
class PEmptyState extends StatelessWidget {
  const PEmptyState({
    super.key,
    required this.title,
    this.description,
    this.icon = Icons.inbox_outlined,
    this.action,
  });

  final String title;
  final String? description;
  final IconData icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(color: PColors.bgLayerFill, shape: BoxShape.circle),
              child: Icon(icon, size: 30, color: PColors.fgNeutralMuted),
            ),
            const SizedBox(height: 16),
            Text(title, style: PTypo.subtitle2, textAlign: TextAlign.center),
            if (description != null) ...[
              const SizedBox(height: 6),
              Text(description!, style: PTypo.body2.copyWith(color: PColors.fgNeutralMuted), textAlign: TextAlign.center),
            ],
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

class PLoading extends StatelessWidget {
  const PLoading({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(strokeWidth: 2.5),
        ),
      );
}

/// 별점 표시
class PRating extends StatelessWidget {
  const PRating({super.key, required this.value, this.size = 14, this.count});

  final double? value;
  final double size;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size + 2, color: PScale.yellow500),
        const SizedBox(width: 2),
        Text(
          value == null ? '-' : value!.toStringAsFixed(1),
          style: PTypo.label3.copyWith(fontSize: size - 1),
        ),
        if (count != null)
          Text(' ($count)', style: PTypo.caption2.copyWith(fontSize: size - 2)),
      ],
    );
  }
}

/// 라벨-값 한 줄 (상세 정보 표)
class PInfoRow extends StatelessWidget {
  const PInfoRow({super.key, required this.label, required this.value, this.valueStyle});

  final String label;
  final String value;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 72,
            child: Text(label, style: PTypo.body2.copyWith(color: PColors.fgNeutralMuted)),
          ),
          Expanded(child: Text(value, style: valueStyle ?? PTypo.body2)),
        ],
      ),
    );
  }
}

/// 리스트 메뉴 아이템 (나의 포마토 등)
class PListTile extends StatelessWidget {
  const PListTile({
    super.key,
    required this.title,
    this.icon,
    this.trailing,
    this.onTap,
    this.titleColor,
  });

  final String title;
  final IconData? icon;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: PSpace.gutter, vertical: 14),
        child: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 22, color: titleColor ?? PColors.fgNeutral),
              const SizedBox(width: 12),
            ],
            Expanded(child: Text(title, style: PTypo.body1.copyWith(color: titleColor))),
            trailing ?? const Icon(Icons.chevron_right_rounded, color: PColors.fgPlaceholder),
          ],
        ),
      ),
    );
  }
}

/// 토스트 (SEED Snackbar)
void showPToast(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
}

/// 확인 다이얼로그 (SEED AlertDialog)
Future<bool> showPConfirm(
  BuildContext context, {
  required String title,
  String? description,
  String confirmLabel = '확인',
  String cancelLabel = '취소',
  bool danger = false,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: PColors.bgLayerDefault,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PRadius.r16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 40),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: PTypo.subtitle1),
            if (description != null) ...[
              const SizedBox(height: 8),
              Text(description, style: PTypo.body2.copyWith(color: PColors.fgNeutralSubtle)),
            ],
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _DialogButton(
                    label: cancelLabel,
                    bg: PColors.bgLayerFill,
                    fg: PColors.fgNeutral,
                    onTap: () => Navigator.pop(ctx, false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DialogButton(
                    label: confirmLabel,
                    bg: danger ? PColors.danger : PColors.primary,
                    fg: Colors.white,
                    onTap: () => Navigator.pop(ctx, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  return result ?? false;
}

class _DialogButton extends StatelessWidget {
  const _DialogButton({required this.label, required this.bg, required this.fg, required this.onTap});

  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(PRadius.r8),
      child: InkWell(
        borderRadius: BorderRadius.circular(PRadius.r8),
        onTap: onTap,
        child: SizedBox(
          height: 44,
          child: Center(child: Text(label, style: PTypo.label1.copyWith(color: fg))),
        ),
      ),
    );
  }
}

/// SEED 스타일 바텀시트 (핸들 + 제목)
Future<T?> showPBottomSheet<T>(
  BuildContext context, {
  String? title,
  required WidgetBuilder builder,
  bool isScrollControlled = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              decoration: BoxDecoration(
                color: PColors.strokeStrong,
                borderRadius: BorderRadius.circular(PRadius.full),
              ),
            ),
          ),
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(PSpace.gutter + 4, 12, PSpace.gutter, 8),
              child: Text(title, style: PTypo.title3),
            ),
          Flexible(child: builder(ctx)),
        ],
      ),
    ),
  );
}

/// 액션 시트 (더보기 메뉴)
class PActionItem {
  const PActionItem(this.label, this.onTap, {this.danger = false});
  final String label;
  final VoidCallback onTap;
  final bool danger;
}

Future<void> showPActionSheet(BuildContext context, List<PActionItem> items) {
  return showPBottomSheet(
    context,
    builder: (ctx) => SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in items)
            InkWell(
              onTap: () {
                Navigator.pop(ctx);
                item.onTap();
              },
              child: Container(
                height: 56,
                alignment: Alignment.center,
                child: Text(
                  item.label,
                  style: PTypo.label1.copyWith(
                    color: item.danger ? PColors.danger : PColors.fgNeutral,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// 밑줄 탭바 (SEED Tabs)
class PTabBar extends StatelessWidget implements PreferredSizeWidget {
  const PTabBar({super.key, required this.tabs, this.controller});

  final List<String> tabs;
  final TabController? controller;

  @override
  Size get preferredSize => const Size.fromHeight(46);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: PColors.strokeDivider)),
      ),
      child: TabBar(
        controller: controller,
        tabs: [for (final t in tabs) Tab(text: t, height: 45)],
        labelColor: PColors.fgNeutral,
        unselectedLabelColor: PColors.fgNeutralMuted,
        labelStyle: PTypo.label1,
        unselectedLabelStyle: PTypo.label1.copyWith(fontWeight: FontWeight.w500),
        indicatorColor: PColors.fgNeutral,
        indicatorWeight: 2,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }
}
