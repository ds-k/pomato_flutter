import 'package:material_ui/material_ui.dart';

/// Pomato Glass — 포마토 오렌지 기반, iOS 26 Liquid Glass 스타일 디자인 시스템.
///
/// 구조: [PScale](원색 팔레트) → [PPalette](라이트/다크 시맨틱 토큰) → 컴포넌트.
/// 화면 코드에서는 `context.p.xxx` 로 시맨틱 토큰만 사용한다.
abstract final class PScale {
  static const orange50 = Color(0xFFFFF4EC);
  static const orange100 = Color(0xFFFFE4D1);
  static const orange200 = Color(0xFFFFC7A1);
  static const orange300 = Color(0xFFFFA266);
  static const orange400 = Color(0xFFFF7E2E);
  static const orange500 = Color(0xFFFF5F02);
  static const orange600 = Color(0xFFE85400);
  static const orange700 = Color(0xFFC24500);
  static const orange900 = Color(0xFF3D1A05);

  static const green = Color(0xFF34C759);
  static const greenDark = Color(0xFF30D158);
  static const blue = Color(0xFF0A84FF);
  static const red = Color(0xFFFF3B30);
  static const redDark = Color(0xFFFF453A);
  static const yellow = Color(0xFFFFB800);
  static const purple = Color(0xFFAF52DE);
  static const pink = Color(0xFFFF2D55);
  static const teal = Color(0xFF30B0C7);
  static const indigo = Color(0xFF5856D6);

  // 캐릭터 카드 액센트 (포마토의 제안 등)
  static const lavender50 = Color(0xFFF1E8FF);
  static const lavender = Color(0xFFB07CFF);
  static const lavender700 = Color(0xFF5B2FC9);
}

/// 라이트/다크에 따라 바뀌는 시맨틱 토큰
@immutable
class PPalette extends ThemeExtension<PPalette> {
  const PPalette({
    required this.brightness,
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.primarySoft,
    required this.fg,
    required this.fgSecondary,
    required this.fgTertiary,
    required this.fgPlaceholder,
    required this.fgBrand,
    required this.bg,
    required this.bgGrouped,
    required this.bgElevated,
    required this.fill,
    required this.fillStrong,
    required this.separator,
    required this.glassTint,
    required this.glassRimLight,
    required this.glassRimShade,
    required this.glassShadow,
    required this.success,
    required this.danger,
    required this.warning,
    required this.info,
  });

  final Brightness brightness;

  // Brand
  final Color primary;
  final Color primaryPressed;
  final Color onPrimary;
  final Color primarySoft;

  // Label (iOS label / secondaryLabel / tertiaryLabel / placeholder)
  final Color fg;
  final Color fgSecondary;
  final Color fgTertiary;
  final Color fgPlaceholder;
  final Color fgBrand;

  // Background
  final Color bg;
  final Color bgGrouped;
  final Color bgElevated;
  final Color fill;
  final Color fillStrong;
  final Color separator;

  // Liquid Glass
  final Color glassTint;
  final Color glassRimLight;
  final Color glassRimShade;
  final Color glassShadow;

  // Status
  final Color success;
  final Color danger;
  final Color warning;
  final Color info;

  bool get isDark => brightness == Brightness.dark;

  static const light = PPalette(
    brightness: Brightness.light,
    primary: PScale.orange500,
    primaryPressed: PScale.orange600,
    onPrimary: Colors.white,
    primarySoft: PScale.orange50,
    fg: Color(0xFF111114),
    fgSecondary: Color(0x993C3C43),
    fgTertiary: Color(0x663C3C43),
    fgPlaceholder: Color(0x4D3C3C43),
    fgBrand: PScale.orange600,
    bg: Colors.white,
    bgGrouped: Color(0xFFF2F2F7),
    bgElevated: Colors.white,
    fill: Color(0x1F787880),
    fillStrong: Color(0x33787880),
    separator: Color(0x2E3C3C43),
    glassTint: Color(0x8CFFFFFF),
    glassRimLight: Color(0xF2FFFFFF),
    glassRimShade: Color(0x1F000000),
    glassShadow: Color(0x1A1F1206),
    success: PScale.green,
    danger: PScale.red,
    warning: PScale.yellow,
    info: PScale.blue,
  );

  static const dark = PPalette(
    brightness: Brightness.dark,
    primary: PScale.orange400,
    primaryPressed: PScale.orange500,
    onPrimary: Colors.white,
    primarySoft: Color(0xFF33200F),
    fg: Colors.white,
    fgSecondary: Color(0x99EBEBF5),
    fgTertiary: Color(0x4DEBEBF5),
    fgPlaceholder: Color(0x4DEBEBF5),
    fgBrand: PScale.orange300,
    bg: Colors.black,
    bgGrouped: Colors.black,
    bgElevated: Color(0xFF1C1C1E),
    fill: Color(0x3D787880),
    fillStrong: Color(0x5C787880),
    separator: Color(0x99545458),
    glassTint: Color(0x732C2C2E),
    glassRimLight: Color(0x59FFFFFF),
    glassRimShade: Color(0x33000000),
    glassShadow: Color(0x66000000),
    success: PScale.greenDark,
    danger: PScale.redDark,
    warning: PScale.yellow,
    info: PScale.blue,
  );

  @override
  PPalette copyWith() => this;

  @override
  PPalette lerp(PPalette? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return PPalette(
      brightness: t < 0.5 ? brightness : other.brightness,
      primary: l(primary, other.primary),
      primaryPressed: l(primaryPressed, other.primaryPressed),
      onPrimary: l(onPrimary, other.onPrimary),
      primarySoft: l(primarySoft, other.primarySoft),
      fg: l(fg, other.fg),
      fgSecondary: l(fgSecondary, other.fgSecondary),
      fgTertiary: l(fgTertiary, other.fgTertiary),
      fgPlaceholder: l(fgPlaceholder, other.fgPlaceholder),
      fgBrand: l(fgBrand, other.fgBrand),
      bg: l(bg, other.bg),
      bgGrouped: l(bgGrouped, other.bgGrouped),
      bgElevated: l(bgElevated, other.bgElevated),
      fill: l(fill, other.fill),
      fillStrong: l(fillStrong, other.fillStrong),
      separator: l(separator, other.separator),
      glassTint: l(glassTint, other.glassTint),
      glassRimLight: l(glassRimLight, other.glassRimLight),
      glassRimShade: l(glassRimShade, other.glassRimShade),
      glassShadow: l(glassShadow, other.glassShadow),
      success: l(success, other.success),
      danger: l(danger, other.danger),
      warning: l(warning, other.warning),
      info: l(info, other.info),
    );
  }
}

extension PContext on BuildContext {
  PPalette get p => Theme.of(this).extension<PPalette>() ?? PPalette.light;
}

/// iOS 타입 스케일 (Pretendard). 색은 DefaultTextStyle(fg)을 따르고, 필요 시 copyWith.
abstract final class PTypo {
  static const _base = TextStyle(
    fontFamily: 'Pretendard',
    letterSpacing: -0.3,
    height: 1.3,
  );

  static final largeTitle = _base.copyWith(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.6,
  );
  static final title1 = _base.copyWith(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.5,
  );
  static final title2 = _base.copyWith(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );
  static final title3 = _base.copyWith(
    fontSize: 19,
    fontWeight: FontWeight.w700,
  );
  static final headline = _base.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.w600,
  );
  static final body = _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );
  static final bodyStrong = _base.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.45,
  );
  static final callout = _base.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w500,
  );
  static final subhead = _base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
  );
  static final subheadStrong = _base.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w600,
  );
  static final footnote = _base.copyWith(
    fontSize: 13,
    fontWeight: FontWeight.w400,
  );
  static final caption = _base.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: -0.1,
  );
  static final caption2 = _base.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
  );
}

extension PTextStyleX on TextStyle {
  TextStyle c(Color color) => copyWith(color: color);
}

/// 동심원(concentric) 코너 — 바깥 radius = 안쪽 radius + padding
abstract final class PRadius {
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 22.0;
  static const xl = 28.0;
  static const sheet = 34.0;
  static const full = 999.0;
}

abstract final class PSpace {
  static const gutter = 16.0;

  /// 플로팅 바(탭바/액션바)와 화면 가장자리 간격
  static const floatMargin = 14.0;
  static const navBarHeight = 52.0;
  static const tabBarHeight = 62.0;
}

abstract final class PMotion {
  static const fast = Duration(milliseconds: 160);
  static const normal = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 420);
  static const curve = Curves.easeOutCubic;

  /// 유리가 눌렸다 튀어오르는 느낌
  static const spring = Curves.elasticOut;
  static const emphasized = Cubic(0.2, 0.9, 0.1, 1.05);
}

/// 플랫 + 엣지: 블러 없는 단색 하드 그림자로 '스티커' 같은 입체감을 준다.
/// 내비게이션 계층(유리)과 구분되는 캔버스 계층의 표현 방식.
abstract final class PEdge {
  /// 기본 엣지 두께
  static const depth = 3.0;

  /// 채움색보다 한 톤 어두운 엣지 색
  static Color of(Color fill, {double amount = 0.22}) =>
      Color.lerp(fill, Colors.black, amount)!;

  /// 흰 카드 등 밝은 면의 엣지 (라이트: 연회색 / 다크: 검정)
  static Color neutral(PPalette p) =>
      p.isDark ? Colors.black : const Color(0xFFE3E3EA);

  static List<BoxShadow> shadow(Color color, {double depth = PEdge.depth}) => [
    BoxShadow(color: color, offset: Offset(0, depth), blurRadius: 0),
  ];
}
