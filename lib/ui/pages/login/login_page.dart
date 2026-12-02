import 'package:flutter/material.dart';

import '../../../design/design.dart';
import '../layout/layout_page.dart';
import 'widget/login_bottom_sheet.dart';
import 'widget/onboarding_illustrations.dart';

class _Slide {
  const _Slide(this.illustration, this.title, this.description);
  final Widget illustration;
  final String title;
  final String description;
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _pageController = PageController();
  int _current = 0;

  static const _slides = [
    _Slide(
      OnboardingProjects(),
      '작은 일도 부담 없이\n맡겨보세요',
      '로고, 상세페이지, 간단한 개발까지\n소규모 외주를 쉽고 빠르게',
    ),
    _Slide(
      OnboardingMatch(),
      '내 일에 딱 맞는\n프리랜서를 만나요',
      '지원서와 후기를 비교하고\n채팅으로 바로 이야기해요',
    ),
    _Slide(
      OnboardingDone(),
      '완료까지\n포마토가 함께해요',
      '진행 상황을 한눈에 보고\n끝나면 서로 후기를 남겨요',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (i) => setState(() => _current = i),
                itemCount: _slides.length,
                itemBuilder: (context, i) {
                  final s = _slides[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        s.illustration,
                        const SizedBox(height: 32),
                        Text(s.title, style: PTypo.title2, textAlign: TextAlign.center),
                        const SizedBox(height: 10),
                        Text(
                          s.description,
                          style: PTypo.body1.copyWith(color: PColors.fgNeutralMuted),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (i) => AnimatedContainer(
                  duration: PMotion.normal,
                  width: _current == i ? 18 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(PRadius.full),
                    color: _current == i ? PColors.primary : PColors.strokeNeutral,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: PSpace.gutter),
              child: PButton(label: '시작하기', onPressed: () => showLoginBottomSheet(context)),
            ),
            const SizedBox(height: 8),
            PButton(
              label: '먼저 둘러볼게요',
              variant: PButtonVariant.ghost,
              size: PButtonSize.medium,
              expand: false,
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LayoutPage()),
                (_) => false,
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
