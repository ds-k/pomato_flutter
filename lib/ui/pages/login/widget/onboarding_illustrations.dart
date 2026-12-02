import 'package:flutter/material.dart';

import '../../../../data/models/category.dart';
import '../../../../design/design.dart';
import '../../../widgets/project_widgets.dart';

/// 온보딩 일러스트 — 디자인 시스템 컴포넌트로 실제 화면 일부를 보여준다.
class _Frame extends StatelessWidget {
  const _Frame({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      height: 240,
      decoration: BoxDecoration(
        color: PColors.primaryLow,
        borderRadius: BorderRadius.circular(28),
      ),
      alignment: Alignment.center,
      child: child,
    );
  }
}

BoxDecoration _card() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(PRadius.r12),
      boxShadow: [
        BoxShadow(color: PScale.orange700.withValues(alpha: 0.08), blurRadius: 16, offset: const Offset(0, 6)),
      ],
    );

class OnboardingProjects extends StatelessWidget {
  const OnboardingProjects({super.key});

  @override
  Widget build(BuildContext context) {
    Widget row(ProjectCategory c, String title, String price) => Container(
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.all(10),
          width: 240,
          decoration: _card(),
          child: Row(
            children: [
              CategoryThumb(c, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: PTypo.label3, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(price, style: PTypo.label3.copyWith(color: PColors.fgBrand)),
                  ],
                ),
              ),
            ],
          ),
        );
    return _Frame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          row(ProjectCategory.design, '베이커리 로고 리뉴얼', '400,000원'),
          row(ProjectCategory.development, '예약 기능 매장 홈페이지', '1,500,000원'),
          row(ProjectCategory.video, '인스타 릴스 편집 8개', '320,000원'),
        ],
      ),
    );
  }
}

class OnboardingMatch extends StatelessWidget {
  const OnboardingMatch({super.key});

  @override
  Widget build(BuildContext context) {
    return _Frame(
      child: SizedBox(
        width: 250,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: _card(),
              child: Row(
                children: [
                  const PAvatar(name: '포근한디자이너', size: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('포근한디자이너', style: PTypo.label3),
                        const PRating(value: 4.9, count: 32, size: 12),
                      ],
                    ),
                  ),
                  const PBadge('380,000원', tone: PBadgeTone.brand),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Text('시안 3종까지 드릴게요!', style: PTypo.label3),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(color: PColors.primary, borderRadius: BorderRadius.circular(16)),
                child: Text('좋아요, 함께해요!', style: PTypo.label3.copyWith(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OnboardingDone extends StatelessWidget {
  const OnboardingDone({super.key});

  @override
  Widget build(BuildContext context) {
    return _Frame(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: const BoxDecoration(color: PColors.primary, shape: BoxShape.circle),
            child: const Icon(Icons.check_rounded, color: Colors.white, size: 34),
          ),
          const SizedBox(height: 14),
          Container(
            width: 240,
            padding: const EdgeInsets.all(12),
            decoration: _card(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  for (var i = 0; i < 5; i++) const Icon(Icons.star_rounded, size: 18, color: PScale.yellow500),
                ]),
                const SizedBox(height: 4),
                Text('소통이 빠르고 결과물도 최고예요!', style: PTypo.label3),
                const SizedBox(height: 2),
                Text('동네빵집사장 · 가게 명함 디자인', style: PTypo.caption2),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
