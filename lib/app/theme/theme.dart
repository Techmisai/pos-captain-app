import 'package:flutter/material.dart';
import 'colors.dart';

ThemeData posTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: PosColors.bg,
  fontFamily: 'Roboto',

  colorScheme: const ColorScheme.dark(
    primary: PosColors.green,
    secondary: PosColors.blue,
  ),

  dividerColor: PosColors.border,

  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: PosColors.panel,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
  ),
);