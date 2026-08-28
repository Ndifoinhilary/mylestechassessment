import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static const overlayStyle = SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.char,
    systemNavigationBarIconBrightness: Brightness.light,
  );

  static ThemeData build() {
    const scheme = ColorScheme.dark(
      primary: AppColors.saffron,
      onPrimary: AppColors.char,
      secondary: AppColors.chili,
      onSecondary: AppColors.cream,
      surface: AppColors.ember,
      onSurface: AppColors.cream,
      error: AppColors.chili,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.char,
      fontFamily: 'Manrope',
      splashFactory: InkSparkle.splashFactory,
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.saffron,
      ),
      textTheme: const TextTheme(
        displayLarge: AppType.hero,
        headlineMedium: AppType.title,
        titleMedium: AppType.dish,
        bodyMedium: AppType.body,
        bodySmall: AppType.small,
        labelSmall: AppType.micro,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        },
      ),
    );
  }
}
