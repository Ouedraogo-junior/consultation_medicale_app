import 'package:flutter/material.dart';

// ================================================================
// PALETTE
// ================================================================
class AppColors {
  AppColors._();

  static const primary             = Color(0xFF00154A);
  static const primaryContainer    = Color(0xFF1A2B5F);
  static const onPrimary           = Color(0xFFFFFFFF);

  static const secondary           = Color(0xFF755B00);
  static const secondaryContainer  = Color(0xFFFED977);
  static const onSecondary         = Color(0xFFFFFFFF);

  static const surface             = Color(0xFFFDF8FD);
  static const onSurface           = Color(0xFF1C1B1F);
  static const onSurfaceVariant    = Color(0xFF45464F);

  static const surfaceContainerHigh    = Color(0xFFEBE7EC);
  static const surfaceContainerHighest = Color(0xFFE5E1E7);

  static const outline             = Color(0xFF757680);
  static const outlineVariant      = Color(0xFFC5C6D1);

  static const error               = Color(0xFFBA1A1A);
  static const errorContainer      = Color(0xFFFFDAD6);

  // Statuts patients
  static const statutVert          = Color(0xFF2E7D32);
  static const statutVertBg        = Color(0xFFE8F5E9);
  static const statutOrange        = Color(0xFFE65100);
  static const statutOrangeBg      = Color(0xFFFFF3E0);
  static const statutRouge         = Color(0xFFBA1A1A);
  static const statutRougeBg       = Color(0xFFFFDAD6);

  // Logo
  static const logoGold            = Color(0xFFC9A84C);
}

// ================================================================
// TYPOGRAPHIE
// ================================================================
class AppTextStyles {
  AppTextStyles._();

  static const String _font = 'Inter';

  static const headlineLg = TextStyle(
    fontFamily: _font,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.56,
    color: AppColors.primary,
  );

  static const headlineMd = TextStyle(
    fontFamily: _font,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static const titleLg = TextStyle(
    fontFamily: _font,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static const titleMd = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColors.onSurface,
  );

  static const bodyLg = TextStyle(
    fontFamily: _font,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
  );

  static const bodyMd = TextStyle(
    fontFamily: _font,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurface,
  );

  static const bodySm = TextStyle(
    fontFamily: _font,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurfaceVariant,
    height: 1.5,
  );

  static const labelLg = TextStyle(
    fontFamily: _font,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.1,
    color: AppColors.onSurface,
  );

  static const labelSm = TextStyle(
    fontFamily: _font,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    letterSpacing: 1.5,
    color: AppColors.onSurfaceVariant,
  );

  static const caption = TextStyle(
    fontFamily: _font,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.onSurfaceVariant,
  );
}

// ================================================================
// DÉCORATIONS & STYLES RÉUTILISABLES
// ================================================================
class AppStyles {
  AppStyles._();

  // Input decoration commune (email, mot de passe, champs formulaires)
  static InputDecoration inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
      floatingLabelStyle: AppTextStyles.caption.copyWith(color: AppColors.primary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.error, width: 2),
      ),
      filled: true,
      fillColor: Colors.transparent,
    );
  }

  // Bouton principal (filled)
  static ButtonStyle primaryButton({double height = 48}) {
    return ElevatedButton.styleFrom(
      backgroundColor: AppColors.primaryContainer,
      foregroundColor: AppColors.onPrimary,
      disabledBackgroundColor: AppColors.outlineVariant,
      disabledForegroundColor: Colors.white54,
      minimumSize: Size(double.infinity, height),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      elevation: 1,
      textStyle: AppTextStyles.labelLg,
    );
  }

  // Bouton secondaire (outlined)
  static ButtonStyle outlinedButton({double height = 44}) {
    return OutlinedButton.styleFrom(
      foregroundColor: AppColors.onSurfaceVariant,
      side: const BorderSide(color: AppColors.outlineVariant),
      minimumSize: Size(double.infinity, height),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      textStyle: AppTextStyles.labelLg,
    );
  }

  // Card standard
  static BoxDecoration cardDecoration({Color? color, double radius = 12}) {
    return BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.outlineVariant),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  // Badge statut patient
  static Color statutColor(String statut) {
    switch (statut) {
      case 'orange': return AppColors.statutOrange;
      case 'rouge':  return AppColors.statutRouge;
      default:       return AppColors.statutVert;
    }
  }

  static Color statutBgColor(String statut) {
    switch (statut) {
      case 'orange': return AppColors.statutOrangeBg;
      case 'rouge':  return AppColors.statutRougeBg;
      default:       return AppColors.statutVertBg;
    }
  }

  static String statutLabel(String statut) {
    switch (statut) {
      case 'orange': return 'Consultation recommandée';
      case 'rouge':  return 'Urgence';
      default:       return 'Suivi régulier';
    }
  }
}

// ================================================================
// THEME MATERIAL 3
// ================================================================
class AppTheme {
  AppTheme._();

  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: AppColors.onPrimary,
        primaryContainer: AppColors.primaryContainer,
        secondary: AppColors.secondary,
        onSecondary: AppColors.onSecondary,
        secondaryContainer: AppColors.secondaryContainer,
        surface: AppColors.surface,
        onSurface: AppColors.onSurface,
        onSurfaceVariant: AppColors.onSurfaceVariant,
        outline: AppColors.outline,
        outlineVariant: AppColors.outlineVariant,
        error: AppColors.error,
        errorContainer: AppColors.errorContainer,
      ),
      fontFamily: 'Inter',
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: AppTextStyles.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
        floatingLabelStyle: AppTextStyles.caption.copyWith(color: AppColors.primary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        filled: true,
        fillColor: Colors.transparent,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryContainer,
          foregroundColor: AppColors.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 1,
          textStyle: AppTextStyles.labelLg,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.onSurfaceVariant,
          side: const BorderSide(color: AppColors.outlineVariant),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: AppTextStyles.labelLg,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTextStyles.titleLg,
      ),
      scaffoldBackgroundColor: AppColors.surface,
      dividerColor: AppColors.outlineVariant,
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.primary;
          return Colors.transparent;
        }),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    );
  }
}