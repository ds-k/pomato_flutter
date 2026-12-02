import 'package:material_ui/material_ui.dart';

import '../../../../data/models/category.dart';
import '../../../../design/design.dart';
import '../../../widgets/project_widgets.dart';

/// 온보딩 배경: 단색 면 몇 개로만 구성한 플랫 배경
class GlowBackground extends StatelessWidget {
  const GlowBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget shape(double size, Color c, {double radius = 999, double angle = 0}) => Transform.rotate(
          angle: angle,
          child: Container(width: size, height: size, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(radius))),
        );
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: p.bg)),
        Positioned(top: -140, right: -120, child: shape(420, p.primarySoft)),
        Positioned(top: 360, left: -60, child: shape(130, p.primarySoft, radius: 34, angle: 0.35)),
        Positioned(top: 90, left: 30, child: shape(14, PomatoColors.leaf)),
        Positioned(top: 300, right: 40, child: shape(10, p.primary)),
        Positioned.fill(child: child),
      ],
    );
  }
}

/// 플랫 스티커 카드: 단색 면 + 얇은 테두리 + 하드 엣지
class _Sticker extends StatelessWidget {
  const _Sticker({required this.child, this.padding = const EdgeInsets.all(12), this.width, this.color});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? width;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final fill = color ?? p.bgElevated;
    return Container(
      width: width,
      padding: padding,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(PRadius.lg),
        border: Border.all(color: color == null ? p.separator : PEdge.of(fill, amount: 0.1), width: 1.2),
        boxShadow: PEdge.shadow(color == null ? PEdge.neutral(p) : PEdge.of(fill), depth: 4),
      ),
      child: child,
    );
  }
}

class OnboardingProjects extends StatelessWidget {
  const OnboardingProjects({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget row(ProjectCategory c, String title, String price, double dx, double angle) => Transform.translate(
          offset: Offset(dx, 0),
          child: Transform.rotate(
            angle: angle,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: _Sticker(
                width: 236,
                padding: const EdgeInsets.all(10),
                child: Row(children: [
                  CategoryThumb(c, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(title, style: PTypo.subheadStrong.c(p.fg), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(price, style: PTypo.subheadStrong.c(p.fgBrand)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(mainAxisSize: MainAxisSize.min, children: [
          row(ProjectCategory.design, '베이커리 로고 리뉴얼', '400,000원', -24, -0.03),
          row(ProjectCategory.development, '예약 기능 매장 홈페이지', '1,500,000원', 8, 0.02),
          row(ProjectCategory.video, '인스타 릴스 편집 8개', '320,000원', -12, -0.015),
        ]),
        const Positioned(right: -34, bottom: -26, child: PMascot(size: 92, mood: PomatoMood.wink, animate: true)),
      ],
    );
  }
}

class OnboardingMatch extends StatelessWidget {
  const OnboardingMatch({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return SizedBox(
      width: 280,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Sticker(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              const PAvatar(name: '포근한디자이너', size: 42),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('포근한디자이너', style: PTypo.subheadStrong.c(p.fg)),
                  const PRating(value: 4.9, count: 32, size: 12),
                ]),
              ),
              const PBadge('380,000원', tone: PBadgeTone.brand),
            ]),
          ),
          const SizedBox(height: 14),
          _Sticker(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Text('시안 3종까지 드릴게요!', style: PTypo.subheadStrong.c(p.fg)),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _Sticker(
                color: p.primary,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                child: Text('좋아요, 함께해요!', style: PTypo.subheadStrong.c(Colors.white)),
              ),
              const SizedBox(width: 6),
              const PMascot(size: 64, mood: PomatoMood.love, animate: true),
            ],
          ),
        ],
      ),
    );
  }
}

class OnboardingDone extends StatelessWidget {
  const OnboardingDone({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      const PMascot(size: 120, mood: PomatoMood.cheer, animate: true),
      const SizedBox(height: 14),
      _Sticker(
        padding: const EdgeInsets.all(14),
        width: 260,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [for (var i = 0; i < 5; i++) const Icon(Icons.star_rounded, size: 20, color: PScale.yellow)]),
          const SizedBox(height: 6),
          Text('소통이 빠르고 결과물도 최고예요!', style: PTypo.subheadStrong.c(p.fg)),
          const SizedBox(height: 2),
          Text('동네빵집사장 · 가게 명함 디자인', style: PTypo.caption.c(p.fgSecondary)),
        ]),
      ),
    ]);
  }
}
