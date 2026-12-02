import 'package:material_ui/material_ui.dart';

/// 의뢰 분야. 플랫 썸네일/히어로에 쓰는 단색을 가진다.
enum ProjectCategory {
  design('DESIGN', '디자인', Icons.palette_rounded, Color(0xFFFF6B1A)),
  development('DEVELOPMENT', '개발', Icons.code_rounded, Color(0xFF3D6BFF)),
  video('VIDEO', '영상·사진', Icons.videocam_rounded, Color(0xFF9B51E0)),
  marketing('MARKETING', '마케팅', Icons.campaign_rounded, Color(0xFFF2416B)),
  writing('WRITING', '글쓰기', Icons.edit_rounded, Color(0xFF1FA463)),
  translation(
    'TRANSLATION',
    '번역·통역',
    Icons.translate_rounded,
    Color(0xFF1597B5),
  ),
  etc('ETC', '기타', Icons.auto_awesome_rounded, Color(0xFF7A7F8C));

  const ProjectCategory(this.key, this.label, this.icon, this.color);
  final String key;
  final String label;
  final IconData icon;
  final Color color;

  static ProjectCategory fromKey(String? key) =>
      values.firstWhere((c) => c.key == key, orElse: () => ProjectCategory.etc);
}
