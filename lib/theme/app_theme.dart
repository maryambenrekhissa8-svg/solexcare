import 'package:flutter/material.dart';

/// Palette de couleurs SolexCare, tirée du logo Solex PV.
/// Bleu Solex = couleur principale, orange soleil = accent (production, mise en avant).
class AppColors {
  static const Color primary = Color(0xFF324194); // bleu du logo Solex
  static const Color primaryDark = Color(0xFF212C6B);
  static const Color secondary = Color(0xFFF59D21); // orange soleil du logo
  static const Color secondarySoft = Color(0xFFECEEF8); // fond bleu très léger

  static const Color background = Color(0xFFFFFFFF); // blanc (fond principal)
  static const Color surface = Color(0xFFF4F5F9); // gris très clair (cartes, sections)
  static const Color border = Color(0xFFE5E7EF);

  static const Color textPrimary = Color(0xFF1F2433); // gris foncé (textes)
  static const Color textSecondary = Color(0xFF6B7083);

  static const Color success = Color(0xFF2E9E5B); // vert : positif, terminé, sous garantie
  static const Color warning = Color(0xFFE0A800);
  static const Color danger = Color(0xFFE04F4F);
  static const Color info = Color(0xFF4F7CF7);
  static const Color consumption = Color(0xFF9EA3B5); // courbe de consommation
}

/// Ombres légères et discrètes.
class AppShadows {
  static List<BoxShadow> get soft => [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.06),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];
}

/// Style commun des champs de saisie.
class AppInputs {
  static InputDecoration decoration({
    required String label,
    String? hint,
    IconData? icon,
  }) {
    OutlineInputBorder bordure(Color couleur, [double largeur = 1]) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: couleur, width: largeur),
        );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      alignLabelWithHint: true,
      prefixIcon: icon == null ? null : Icon(icon, color: AppColors.textSecondary),
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: bordure(AppColors.border),
      enabledBorder: bordure(AppColors.border),
      focusedBorder: bordure(AppColors.primary, 1.5),
      errorBorder: bordure(AppColors.danger),
      focusedErrorBorder: bordure(AppColors.danger, 1.5),
    );
  }
}

/// Thème global de l'application.
class AppTheme {
  static ThemeData get light {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.background,
      ),
    );

    final texte = base.textTheme.apply(
      bodyColor: AppColors.textPrimary,
      displayColor: AppColors.textPrimary,
    );

    final rayon = BorderRadius.circular(14);

    return base.copyWith(
      scaffoldBackgroundColor: AppColors.background,
      textTheme: texte.copyWith(
        headlineMedium: texte.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.5),
        headlineSmall: texte.headlineSmall?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.4),
        titleLarge: texte.titleLarge?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -0.3),
        titleMedium: texte.titleMedium?.copyWith(fontWeight: FontWeight.w600),
        titleSmall: texte.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        bodyMedium: texte.bodyMedium?.copyWith(color: AppColors.textSecondary, height: 1.4),
        bodySmall: texte.bodySmall?.copyWith(color: AppColors.textSecondary),
        labelLarge: texte.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        indicatorColor: AppColors.secondarySoft,
        elevation: 0,
        height: 70,
        labelTextStyle: WidgetStateProperty.resolveWith((etats) {
          final actif = etats.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: actif ? FontWeight.w700 : FontWeight.w500,
            color: actif ? AppColors.primary : AppColors.textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((etats) {
          final actif = etats.contains(WidgetState.selected);
          return IconThemeData(
            color: actif ? AppColors.primary : AppColors.textSecondary,
            size: 24,
          );
        }),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.border,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(borderRadius: rayon),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.border),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(borderRadius: rayon),
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primary,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.textPrimary,
        actionTextColor: AppColors.secondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.border, thickness: 1, space: 1),
    );
  }
}
