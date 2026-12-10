import 'package:flutter/material.dart';

/// Palette "luxe" : toutes les couleurs de l'application, au même endroit.
/// Les écrans n'écrivent jamais de couleur "en dur" : ils utilisent AppColors.
class AppColors {
  static const background = Color(0xFF090A10); // fond principal
  static const surface = Color(0xFF151622); // fond secondaire
  static const panel = Color(0xFF0F1018); // cartes de section
  static const gold = Color(0xFFD6B77A); // or champagne
  static const goldSoft = Color(0xFFA98B55); // or doux
  static const violet = Color(0xFF8755E8); // accent violet
  static const cyan = Color(0xFF36C9E8); // accent cyan
  static const silver = Color(0xFFC9CED8); // argent (carte du binôme)
  static const text = Color(0xFFF4F0E8); // texte principal
  static const muted = Color(0xFFA6A6B5); // texte secondaire
  static const line = Color(0x29D6B77A); // bord doré à 16 %
  static const lineSoft = Color(0x14FFFFFF); // bord blanc à 8 %
  static const danger = Color(0xFFE5737B);
}

/// Accent propre à chaque portfolio : violet + champagne pour Lotfi,
/// cyan + argent pour le binôme.
class Accent {
  final Color main;
  final Color second;

  const Accent(this.main, this.second);

  static const violetGold = Accent(AppColors.violet, AppColors.gold);
  static const cyanSilver = Accent(AppColors.cyan, AppColors.silver);

  static Accent of(String name) => name == 'cyan' ? cyanSilver : violetGold;

  LinearGradient get gradient => LinearGradient(
        colors: [main, second],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}

/// Familles de polices intégrées (voir pubspec.yaml).
class Fonts {
  static const serif = 'Cormorant'; // titres élégants
  static const sans = 'Inter'; // textes et interface
}

/// Styles de texte réutilisés.
class AppText {
  /// Grand titre serif (noms, titres de section).
  static TextStyle display(double size,
      {Color color = AppColors.text, FontWeight weight = FontWeight.w600}) {
    return TextStyle(
      fontFamily: Fonts.serif,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.05,
      letterSpacing: size > 40 ? -1 : -0.2,
    );
  }

  /// Petit libellé en capitales espacées ("WELCOME TO OUR SPACE").
  static const eyebrow = TextStyle(
    fontFamily: Fonts.sans,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 2.6,
    color: AppColors.gold,
  );

  static const body = TextStyle(
    fontFamily: Fonts.sans,
    fontSize: 15,
    height: 1.6,
    color: Color(0xFFD9D6D0),
  );

  static const small = TextStyle(
    fontFamily: Fonts.sans,
    fontSize: 13,
    height: 1.5,
    color: AppColors.muted,
  );
}

/// Espacements (système de 8 points).
class Space {
  static const double xs = 4;
  static const double s = 8;
  static const double m = 16;
  static const double l = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

class AppTheme {
  static ThemeData get dark {
    const scheme = ColorScheme.dark(
      primary: AppColors.gold,
      onPrimary: AppColors.background,
      secondary: AppColors.cyan,
      tertiary: AppColors.violet,
      surface: AppColors.surface,
      onSurface: AppColors.text,
      onSurfaceVariant: AppColors.muted,
      error: AppColors.danger,
      outline: AppColors.line,
      outlineVariant: AppColors.lineSoft,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      fontFamily: Fonts.sans,
      scaffoldBackgroundColor: AppColors.background,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.lineSoft),
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: AppColors.text,
        displayColor: AppColors.text,
        fontFamily: Fonts.sans,
      ),
      dividerTheme:
          const DividerThemeData(color: AppColors.lineSoft, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        labelStyle: const TextStyle(color: AppColors.muted),
        hintStyle: const TextStyle(color: AppColors.muted),
        prefixIconColor: AppColors.goldSoft,
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
            borderSide: const BorderSide(color: AppColors.gold, width: 1.2)),
        errorBorder: inputBorder.copyWith(
            borderSide: const BorderSide(color: AppColors.danger)),
        focusedErrorBorder: inputBorder.copyWith(
            borderSide: const BorderSide(color: AppColors.danger, width: 1.2)),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.gold),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: AppColors.goldSoft,
        constraints: BoxConstraints(maxWidth: 640),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surface,
        contentTextStyle: const TextStyle(color: AppColors.text),
        actionTextColor: AppColors.gold,
        width: 440,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: AppColors.line),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.line),
        ),
        textStyle: const TextStyle(color: AppColors.text, fontSize: 12),
      ),
      drawerTheme: const DrawerThemeData(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
      ),
      progressIndicatorTheme:
          const ProgressIndicatorThemeData(color: AppColors.gold),
    );
  }
}
