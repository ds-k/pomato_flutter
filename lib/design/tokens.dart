import 'package:flutter/material.dart';

/// Pomato Seed — 당근 SEED 디자인 시스템의 구조(스케일 팔레트 → 시맨틱 토큰)를
/// 참고해 포마토 오렌지에 맞춘 디자인 토큰.
///
/// 화면 코드에서는 가능하면 [PColors]의 시맨틱 토큰(fg/bg/stroke/primary...)만 사용한다.
abstract class PScale {
  // Orange (브랜드)
  static const orange50 = Color(0xFFFFF4EC);
  static const orange100 = Color(0xFFFFE6D5);
  static const orange200 = Color(0xFFFFCBA8);
  static const orange300 = Color(0xFFFFA670);
  static const orange400 = Color(0xFFFF8239);
  static const orange500 = Color(0xFFFF5F02);
  static const orange600 = Color(0xFFE85400);
  static const orange700 = Color(0xFFC24500);

  // Gray
  static const gray00 = Color(0xFFFFFFFF);
  static const gray50 = Color(0xFFF7F8FA);
  static const gray100 = Color(0xFFF2F3F6);
  static const gray200 = Color(0xFFEAEBEE);
  static const gray300 = Color(0xFFDCDEE3);
  static const gray400 = Color(0xFFD1D3D8);
  static const gray500 = Color(0xFFADB1BA);
  static const gray600 = Color(0xFF868B94);
  static const gray700 = Color(0xFF4D5159);
  static const gray800 = Color(0xFF393A40);
  static const gray900 = Color(0xFF212124);

  static const green50 = Color(0xFFE8FAF4);
  static const green500 = Color(0xFF1AA174);
  static const blue50 = Color(0xFFEAF3FF);
  static const blue500 = Color(0xFF2F7CF6);
  static const red50 = Color(0xFFFFEDEC);
  static const red500 = Color(0xFFF2382A);
  static const yellow50 = Color(0xFFFFF8DB);
  static const yellow500 = Color(0xFFF5A300);
  static const purple50 = Color(0xFFF5EEFF);
  static const purple500 = Color(0xFF8F5BF5);
  static const pink50 = Color(0xFFFFEEF5);
  static const pink500 = Color(0xFFF0508F);
}

abstract class PColors {
  // Brand
  static const primary = PScale.orange500;
  static const primaryPressed = PScale.orange600;
  static const primaryLow = PScale.orange50; // 약한 강조 배경
  static const primaryLowPressed = PScale.orange100;
  static const onPrimary = PScale.gray00;

  // Foreground
  static const fgNeutral = PScale.gray900;
  static const fgNeutralSubtle = PScale.gray700;
  static const fgNeutralMuted = PScale.gray600;
  static const fgPlaceholder = PScale.gray500;
  static const fgDisabled = PScale.gray400;
  static const fgBrand = PScale.orange500;

  // Background
  static const bgLayerDefault = PScale.gray00;
  static const bgLayerFill = PScale.gray100;
  static const bgLayerBasement = PScale.gray50;
  static const bgOverlay = Color(0x80000000);
  static const bgDisabled = PScale.gray200;

  // Stroke
  static const strokeDivider = PScale.gray100;
  static const strokeNeutral = PScale.gray200;
  static const strokeStrong = PScale.gray300;

  // Status
  static const success = PScale.green500;
  static const successLow = PScale.green50;
  static const info = PScale.blue500;
  static const infoLow = PScale.blue50;
  static const danger = PScale.red500;
  static const dangerLow = PScale.red50;
  static const warning = PScale.yellow500;
  static const warningLow = PScale.yellow50;

  // Social
  static const googleStroke = Color(0xFFDADCE0);
  static const apple = Color(0xFF000000);
}

/// 타이포그래피 — Pretendard, SEED 타입 스케일 기반.
abstract class PTypo {
  static const _base = TextStyle(
    fontFamily: 'Pretendard',
    color: PColors.fgNeutral,
    letterSpacing: -0.2,
    height: 1.35,
  );

  static final title1 = _base.copyWith(fontSize: 26, fontWeight: FontWeight.w700, height: 1.3);
  static final title2 = _base.copyWith(fontSize: 22, fontWeight: FontWeight.w700, height: 1.3);
  static final title3 = _base.copyWith(fontSize: 20, fontWeight: FontWeight.w700);
  static final subtitle1 = _base.copyWith(fontSize: 18, fontWeight: FontWeight.w700);
  static final subtitle2 = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w700);
  static final label1 = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w600);
  static final label2 = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w600);
  static final label3 = _base.copyWith(fontSize: 13, fontWeight: FontWeight.w600);
  static final body1 = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5);
  static final body2 = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5);
  static final caption1 = _base.copyWith(fontSize: 13, fontWeight: FontWeight.w400, color: PColors.fgNeutralMuted);
  static final caption2 = _base.copyWith(fontSize: 12, fontWeight: FontWeight.w400, color: PColors.fgNeutralMuted);
}

abstract class PRadius {
  static const r4 = 4.0;
  static const r6 = 6.0;
  static const r8 = 8.0;
  static const r12 = 12.0;
  static const r16 = 16.0;
  static const full = 999.0;
}

abstract class PSpace {
  static const x1 = 4.0;
  static const x2 = 8.0;
  static const x3 = 12.0;
  static const x4 = 16.0;
  static const x5 = 20.0;
  static const x6 = 24.0;
  static const x8 = 32.0;

  /// 화면 좌우 기본 여백
  static const gutter = 16.0;
}

abstract class PMotion {
  static const fast = Duration(milliseconds: 150);
  static const normal = Duration(milliseconds: 250);
  static const curve = Curves.easeOutCubic;
}
