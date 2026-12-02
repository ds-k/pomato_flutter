// 최신 Flutter 에서는 CupertinoPageTransitionsBuilder 가 cupertino 에만 있다
// ignore: unnecessary_import
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'tokens.dart';

ThemeData buildPomatoTheme() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Pretendard',
    colorScheme: ColorScheme.fromSeed(
      seedColor: PColors.primary,
      primary: PColors.primary,
      onPrimary: PColors.onPrimary,
      surface: PColors.bgLayerDefault,
      onSurface: PColors.fgNeutral,
      error: PColors.danger,
    ),
    scaffoldBackgroundColor: PColors.bgLayerDefault,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
  );

  // NOTE: dialog/tabBar 테마는 Flutter 버전마다 타입이 달라(DialogTheme ↔ DialogThemeData)
  // 컴포넌트(showPConfirm, PTabBar)에서 직접 스타일링한다.
  return base.copyWith(
    appBarTheme: AppBarTheme(
      backgroundColor: PColors.bgLayerDefault,
      surfaceTintColor: Colors.transparent,
      foregroundColor: PColors.fgNeutral,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: PTypo.subtitle2,
      iconTheme: const IconThemeData(color: PColors.fgNeutral, size: 24),
    ),
    dividerTheme: const DividerThemeData(
      color: PColors.strokeDivider,
      thickness: 1,
      space: 1,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: PColors.primary,
      selectionColor: PScale.orange100,
      selectionHandleColor: PColors.primary,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: PColors.bgLayerDefault,
      surfaceTintColor: Colors.transparent,
      showDragHandle: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(PRadius.r16)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: PScale.gray900,
      contentTextStyle: PTypo.label2.copyWith(color: Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(PRadius.r8)),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: PColors.primary),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: PColors.bgLayerDefault,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: PColors.primary,
      headerForegroundColor: PColors.onPrimary,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
    }),
  );
}
