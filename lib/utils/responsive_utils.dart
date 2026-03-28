import 'package:flutter/material.dart';

class ResponsiveUtils {
  static bool isMobile(BuildContext context) {
    // Si el lado más corto es menor a 600, lo consideramos móvil (smartphone)
    return MediaQuery.of(context).size.shortestSide < 600;
  }

  static bool isPortrait(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.portrait;
  }
}
