import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Colors from design/stitch/verdant_harvest/DESIGN.md
class W2W {
  static const primary = Color(0xFF156A5C);
  static const primaryContainer = Color(0xFF8CD8C6);
  static const secondaryContainer = Color(0xFFA3EFD8);
  static const tertiary = Color(0xFF8E4E18);
  static const tertiaryContainer = Color(0xFFFFBB8C);
  static const surface = Color(0xFFF4FFF9);
  static const surfaceLow = Color(0xFFD1FEE9);
  static const onSurface = Color(0xFF002116);
  static const onSurfaceVariant = Color(0xFF3F4946);
  static const outline = Color(0xFFBEC9C5);
  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFDAD6);
  static const warning = Color(0xFFF9A825);
}

ThemeData buildTheme({bool arabic = false}) {
  final scheme = ColorScheme.fromSeed(
    seedColor: W2W.primary,
    primary: W2W.primary,
    secondary: const Color(0xFF186A58),
    tertiary: W2W.tertiary,
    error: W2W.error,
    surface: W2W.surface,
  );
  final body = arabic ? GoogleFonts.cairoTextTheme() : GoogleFonts.plusJakartaSansTextTheme();
  TextStyle head({double? fontSize, FontWeight? fontWeight, Color? color}) => arabic
      ? GoogleFonts.cairo(fontSize: fontSize, fontWeight: FontWeight.w700, color: color)
      : GoogleFonts.epilogue(fontSize: fontSize, fontWeight: fontWeight, color: color);
  final text = body.copyWith(
    headlineLarge: head(fontSize: 28, fontWeight: FontWeight.w700, color: W2W.onSurface),
    headlineMedium: head(fontSize: 24, fontWeight: FontWeight.w600, color: W2W.onSurface),
    headlineSmall: head(fontSize: 20, fontWeight: FontWeight.w600, color: W2W.onSurface),
    titleLarge: head(fontSize: 18, fontWeight: FontWeight.w600, color: W2W.onSurface),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: W2W.surface,
    textTheme: text,
    appBarTheme: AppBarTheme(
      backgroundColor: W2W.surface,
      foregroundColor: W2W.onSurface,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: head(fontSize: 20, fontWeight: FontWeight.w600, color: W2W.onSurface),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFFDCEFE7)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: W2W.outline)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: W2W.outline)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: W2W.primary, width: 2)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: (arabic ? GoogleFonts.cairo : GoogleFonts.plusJakartaSans)(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: W2W.secondaryContainer,
      labelTextStyle: WidgetStatePropertyAll((arabic ? GoogleFonts.cairo : GoogleFonts.plusJakartaSans)(fontSize: 12, fontWeight: FontWeight.w600)),
    ),
    // One button family: dark green = the main decision, light green = secondary, outline = optional.
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 48),
        foregroundColor: W2W.primary,
        side: const BorderSide(color: W2W.primary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: (arabic ? GoogleFonts.cairo : GoogleFonts.plusJakartaSans)(fontSize: 15, fontWeight: FontWeight.w600),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: W2W.primary, textStyle: (arabic ? GoogleFonts.cairo : GoogleFonts.plusJakartaSans)(fontWeight: FontWeight.w600)),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: W2W.primary,
      foregroundColor: Colors.white,
      shape: StadiumBorder(),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      contentTextStyle: (arabic ? GoogleFonts.cairo : GoogleFonts.plusJakartaSans)(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
    ),
    chipTheme: ChipThemeData(
      side: BorderSide.none,
      backgroundColor: W2W.surfaceLow,
      selectedColor: W2W.secondaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    dividerTheme: const DividerThemeData(color: Color(0xFFDCEFE7), space: 1),
    expansionTileTheme: const ExpansionTileThemeData(shape: Border(), collapsedShape: Border()),
    // Light, quick transitions between screens on every platform (web included).
    pageTransitionsTheme: const PageTransitionsTheme(builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.fuchsia: FadeForwardsPageTransitionsBuilder(),
    }),
  );
}
