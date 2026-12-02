import 'package:material_ui/material_ui.dart';

/// 의뢰 분야. 썸네일/히어로에 쓰이는 그라데이션을 함께 가진다.
enum ProjectCategory {
  design('DESIGN', '디자인', Icons.palette_rounded, [Color(0xFFFFB067), Color(0xFFFF5F02)]),
  development('DEVELOPMENT', '개발', Icons.code_rounded, [Color(0xFF6FB1FF), Color(0xFF3D5AFE)]),
  video('VIDEO', '영상·사진', Icons.videocam_rounded, [Color(0xFFD59BFF), Color(0xFF8E44E8)]),
  marketing('MARKETING', '마케팅', Icons.campaign_rounded, [Color(0xFFFF9DB8), Color(0xFFF2385F)]),
  writing('WRITING', '글쓰기', Icons.edit_rounded, [Color(0xFF7EE2A8), Color(0xFF16A36A)]),
  translation('TRANSLATION', '번역·통역', Icons.translate_rounded, [Color(0xFF7FE0EC), Color(0xFF1593B0)]),
  etc('ETC', '기타', Icons.auto_awesome_rounded, [Color(0xFFC3C7D1), Color(0xFF7A7F8C)]);

  const ProjectCategory(this.key, this.label, this.icon, this.gradient);
  final String key;
  final String label;
  final IconData icon;
  final List<Color> gradient;

  Color get color => gradient.last;

  static ProjectCategory fromKey(String? key) =>
      values.firstWhere((c) => c.key == key, orElse: () => ProjectCategory.etc);
}
