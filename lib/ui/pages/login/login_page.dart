import 'package:material_ui/material_ui.dart';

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
    _Slide(OnboardingProjects(), '작은 일도 부담 없이\n맡겨보세요', '로고, 상세페이지, 간단한 개발까지\n소규모 외주를 쉽고 빠르게'),
    _Slide(OnboardingMatch(), '내 일에 딱 맞는\n프리랜서를 만나요', '지원서와 후기를 비교하고\n채팅으로 바로 이야기해요'),
    _Slide(OnboardingDone(), '완료까지\n포마토가 함께해요', '진행 상황을 한눈에 보고\n끝나면 서로 후기를 남겨요'),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return Scaffold(
      body: GlowBackground(
        child: SafeArea(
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
                          SizedBox(height: 260, child: Center(child: s.illustration)),
                          const SizedBox(height: 36),
                          Text(s.title, style: PTypo.title1.c(p.fg), textAlign: TextAlign.center),
                          const SizedBox(height: 10),
                          Text(s.description, style: PTypo.body.c(p.fgSecondary), textAlign: TextAlign.center),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Semantics(
                label: '${_slides.length}개 중 ${_current + 1}번째',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    _slides.length,
                    (i) => AnimatedContainer(
                      duration: PMotion.normal,
                      curve: PMotion.emphasized,
                      width: _current == i ? 22 : 7,
                      height: 7,
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(PRadius.full),
                        color: _current == i ? p.primary : p.fillStrong,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: PButton(label: '시작하기', onPressed: () => showLoginBottomSheet(context)),
              ),
              const SizedBox(height: 6),
              PButton(
                label: '먼저 둘러볼게요',
                variant: PButtonVariant.plain,
                size: PButtonSize.medium,
                expand: false,
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const LayoutPage()),
                  (_) => false,
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
