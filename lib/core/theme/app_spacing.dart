import 'package:flutter/widgets.dart';

abstract final class Space {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 20.0;
  static const xxl = 28.0;
  static const xxxl = 40.0;

  static const screenX = EdgeInsets.symmetric(horizontal: 22);
}

abstract final class Radii {
  static const card = BorderRadius.all(Radius.circular(22));
  static const control = BorderRadius.all(Radius.circular(16));
  static const pill = BorderRadius.all(Radius.circular(100));
}
