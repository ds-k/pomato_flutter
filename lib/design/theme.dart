import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

ThemeData buildPomatoTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? PPalette.dark : PPalette.light;
  final base = ThemeData(
    brightness: brightness,
    fontFamily: 'Pretendard',
    colorScheme: ColorScheme.fromSeed(
      seedColor: PScale.orange500,
      brightness: brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      surface: p.bg,
      onSurface: p.fg,
      error: p.danger,
    ),
    scaffoldBackgroundColor: p.bg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: p.fill,
    extensions: [p],
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: p.fg,
      displayColor: p.fg,
      fontFamily: 'Pretendard',
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: brightness == Brightness.dark
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
    ),
    dividerTheme: DividerThemeData(
      color: p.separator,
      thickness: 0.5,
      space: 0.5,
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: p.primary,
      selectionColor: p.primary.withValues(alpha: 0.25),
      selectionHandleColor: p.primary,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: p.primary),
    datePickerTheme: DatePickerThemeData(
      backgroundColor: p.bgElevated,
      surfaceTintColor: Colors.transparent,
      headerBackgroundColor: p.primary,
      headerForegroundColor: p.onPrimary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(PRadius.xl),
      ),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
  );
}
