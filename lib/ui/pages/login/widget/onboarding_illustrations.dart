import 'package:material_ui/material_ui.dart';

import '../../../../data/models/category.dart';
import '../../../../design/design.dart';
import '../../../widgets/project_widgets.dart';

/// 온보딩 배경: 오렌지 빛이 번지는 메시 그라데이션 — 유리 카드가 돋보이도록
class GlowBackground extends StatelessWidget {
  const GlowBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget blob(Color c, double size) => Container(
          width: size,
          height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [c, c.withValues(alpha: 0)])),
        );
    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: p.bg)),
        Positioned(top: -120, left: -100, child: blob(PScale.orange300.withValues(alpha: p.isDark ? 0.45 : 0.75), 420)),
        Positioned(top: 120, right: -140, child: blob(const Color(0xFFFFC371).withValues(alpha: p.isDark ? 0.35 : 0.7), 380)),
        Positioned(top: 300, left: 40, child: blob(PScale.pink.withValues(alpha: p.isDark ? 0.18 : 0.25), 300)),
        Positioned.fill(child: child),
      ],
    );
  }
}

class OnboardingProjects extends StatelessWidget {
  const OnboardingProjects({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    Widget row(ProjectCategory c, String title, String price, double dx) => Transform.translate(
          offset: Offset(dx, 0),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: PGlass(
              borderRadius: BorderRadius.circular(PRadius.lg),
              padding: const EdgeInsets.all(10),
              width: 260,
              child: Row(children: [
                CategoryThumb(c, size: 44),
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
        );
    return Column(mainAxisSize: MainAxisSize.min, children: [
      row(ProjectCategory.design, '베이커리 로고 리뉴얼', '400,000원', -14),
      row(ProjectCategory.development, '예약 기능 매장 홈페이지', '1,500,000원', 14),
      row(ProjectCategory.video, '인스타 릴스 편집 8개', '320,000원', -6),
    ]);
  }
}

class OnboardingMatch extends StatelessWidget {
  const OnboardingMatch({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return SizedBox(
      width: 270,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PGlass(
            borderRadius: BorderRadius.circular(PRadius.lg),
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
          const SizedBox(height: 12),
          PGlass(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            child: Text('시안 3종까지 드릴게요!', style: PTypo.subheadStrong.c(p.fg)),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: PGlass(
              style: PGlassStyle.tinted,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Text('좋아요, 함께해요!', style: PTypo.subheadStrong.c(Colors.white)),
            ),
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
      PGlass(
        circle: true,
        style: PGlassStyle.tinted,
        width: 72,
        height: 72,
        child: const Icon(Icons.check_rounded, color: Colors.white, size: 40),
      ),
      const SizedBox(height: 18),
      PGlass(
        borderRadius: BorderRadius.circular(PRadius.lg),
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
