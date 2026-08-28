import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppType {
  static const _display = 'Fraunces';
  static const _body = 'Manrope';

  static const hero = TextStyle(
    fontFamily: _display,
    fontSize: 44,
    height: 1.02,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.8,
    color: AppColors.cream,
  );

  static const title = TextStyle(
    fontFamily: _display,
    fontSize: 30,
    height: 1.08,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.5,
    color: AppColors.cream,
  );

  static const dish = TextStyle(
    fontFamily: _display,
    fontSize: 21,
    height: 1.15,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: AppColors.cream,
  );

  static const numeral = TextStyle(
    fontFamily: _display,
    fontSize: 20,
    height: 1,
    fontWeight: FontWeight.w700,
    color: AppColors.char,
  );

  static const body = TextStyle(
    fontFamily: _body,
    fontSize: 15,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.ash,
  );

  static const bodyStrong = TextStyle(
    fontFamily: _body,
    fontSize: 15,
    height: 1.45,
    fontWeight: FontWeight.w600,
    color: AppColors.cream,
  );

  static const small = TextStyle(
    fontFamily: _body,
    fontSize: 13,
    height: 1.45,
    fontWeight: FontWeight.w500,
    color: AppColors.ash,
  );

  static const button = TextStyle(
    fontFamily: _body,
    fontSize: 15,
    height: 1,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.1,
  );

  static const micro = TextStyle(
    fontFamily: _body,
    fontSize: 11,
    height: 1.1,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.5,
    color: AppColors.ash,
  );
}
