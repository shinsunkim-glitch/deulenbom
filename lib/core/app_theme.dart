import 'package:flutter/material.dart';

class AppColors {
  AppColors._();
  static const sage = Color(0xFF6B9E72);
  static const sageLight = Color(0xFFB8D8BC);
  static const sagePale = Color(0xFFEEF6EF);
  static const cream = Color(0xFFFAF8F4);
  static const warmWhite = Color(0xFFFFFDF9);
  static const textDark = Color(0xFF2D2A26);
  static const textMid = Color(0xFF5A5650);
  static const textSoft = Color(0xFF8A8580);
  static const textHint = Color(0xFFB5B0AA);
  static const border = Color(0x21786E64);
  static const borderMid = Color(0x38786E64);
  static const mom = Color(0xFF6B9E72);
  static const dad = Color(0xFF5A8FA8);
  static const son = Color(0xFFC9963A);
  static const dau = Color(0xFFB06090);
  static const positive = Color(0xFF2E7D32);
  static const negative = Color(0xFFC62828);
  static const pending = Color(0xFFE65100);
}

class AppTheme {
  AppTheme._();
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.cream,
    colorScheme: const ColorScheme.light(
      primary: AppColors.sage,
      secondary: AppColors.sageLight,
      surface: AppColors.warmWhite,
      onPrimary: Colors.white,
      onSurface: AppColors.textDark,
    ),
    cardTheme: CardThemeData(
      color: AppColors.warmWhite,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border, width: 1.5),
      ),
    ),
    dividerColor: AppColors.border,
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.sage,
        foregroundColor: Colors.white,
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 12.5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textMid,
        side: const BorderSide(color: AppColors.borderMid, width: 1.5),
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontSize: 12.5),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.cream,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(color: AppColors.borderMid, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(color: AppColors.borderMid, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(22),
        borderSide: const BorderSide(color: AppColors.sageLight, width: 1.5),
      ),
      hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 13.5),
    ),
  );
}

class AppLayout {
  AppLayout._();
  static const double sidebarBreakpoint = 768;
  static const double sidebarWidth = 220;
  static bool isDesktop(BuildContext context) =>
      MediaQuery.of(context).size.width >= sidebarBreakpoint;
}

class AppDecorations {
  AppDecorations._();
  static BoxDecoration card({double radius = 16}) => BoxDecoration(
    color: AppColors.warmWhite,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.border, width: 1.5),
    boxShadow: const [
      BoxShadow(color: Color(0x12503C28), blurRadius: 12, offset: Offset(0, 2)),
    ],
  );
  static BoxDecoration cardMd({double radius = 16}) => BoxDecoration(
    color: AppColors.warmWhite,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.border, width: 1.5),
    boxShadow: const [
      BoxShadow(color: Color(0x1C503C28), blurRadius: 20, offset: Offset(0, 4)),
    ],
  );
}
