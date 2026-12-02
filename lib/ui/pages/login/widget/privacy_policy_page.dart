import 'package:material_ui/material_ui.dart';

import '../../../../design/design.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    return PScaffold(
      title: '이용약관',
      largeTitle: true,
      body: PListView(
        h: 20,
        children: [
          Text('이용약관', style: PTypo.largeTitle.c(p.fg)),
          const SizedBox(height: 16),
          Text(
            '제1조 (목적)\n본 약관은 포마토가 제공하는 소규모 외주 중개 서비스의 이용조건 및 절차, 이용자와 포마토의 권리, 의무, 책임사항을 규정함을 목적으로 합니다.',
            style: PTypo.body.copyWith(color: p.fg, height: 1.7),
          ),
          const SizedBox(height: 36),
          Text('개인정보 처리방침', style: PTypo.title2.c(p.fg)),
          const SizedBox(height: 12),
          Text(
            '포마토는 개인정보보호법에 따라 이용자의 개인정보 보호 및 권익을 보호하고 개인정보와 관련한 이용자의 고충을 원활하게 처리할 수 있도록 다음과 같은 처리방침을 두고 있습니다.',
            style: PTypo.body.copyWith(color: p.fg, height: 1.7),
          ),
        ],
      ),
    );
  }
}
