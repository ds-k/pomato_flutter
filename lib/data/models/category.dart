import 'package:flutter/material.dart';
import '../../design/tokens.dart';

enum ProjectCategory {
  design('DESIGN', '디자인', Icons.palette_outlined, PScale.orange50, PScale.orange500),
  development('DEVELOPMENT', '개발', Icons.code_rounded, PScale.blue50, PScale.blue500),
  video('VIDEO', '영상·사진', Icons.videocam_outlined, PScale.purple50, PScale.purple500),
  marketing('MARKETING', '마케팅', Icons.campaign_outlined, PScale.pink50, PScale.pink500),
  writing('WRITING', '글쓰기', Icons.edit_note_rounded, PScale.green50, PScale.green500),
  translation('TRANSLATION', '번역·통역', Icons.translate_rounded, PScale.yellow50, Color(0xFFB87A00)),
  etc('ETC', '기타', Icons.more_horiz_rounded, PScale.gray100, PScale.gray700);

  const ProjectCategory(this.key, this.label, this.icon, this.bg, this.fg);
  final String key;
  final String label;
  final IconData icon;
  final Color bg;
  final Color fg;

  static ProjectCategory fromKey(String? key) =>
      values.firstWhere((c) => c.key == key, orElse: () => ProjectCategory.etc);
}
