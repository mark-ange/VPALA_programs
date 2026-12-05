import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const brand = Color(0xFF781F32);
  static const brandDark = Color(0xFF571526);
  static const brandDeep = Color(0xFF3D101D);
  static const gold = Color(0xFFD6A51D);
  static const goldSoft = Color(0xFFFFF2CE);
  static const paper = Color(0xFFFAF7F5);
  static const surface = Color(0xFFFFFFFF);
  static const inputSurface = Color(0xFFFFFDFB);
  static const inverseMuted = Color(0xFFDBC8C8);
  static const inverseFaint = Color(0xFFA98E91);
  static const ink = Color(0xFF321B22);
  static const muted = Color(0xFF806D71);
  static const line = Color(0xFFEADFE0);
  static const yes = Color(0xFF3F6A4B);
  static const yesSoft = Color(0xFFE7F0E4);
  static const no = Color(0xFF9B563A);
  static const noSoft = Color(0xFFFFF0DF);
}

ThemeData buildAppTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.brand,
    primary: AppColors.brand,
    secondary: AppColors.gold,
    surface: AppColors.surface,
    error: AppColors.no,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.paper,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.paper,
      foregroundColor: AppColors.ink,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.inputSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.brand,
        foregroundColor: AppColors.surface,
        minimumSize: const Size(0, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
  );
}
