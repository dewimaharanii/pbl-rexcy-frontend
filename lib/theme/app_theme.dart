import 'package:flutter/material.dart';

class AppColors {
  // ─── PRIMARY PALETTE (Unified) ────────────────────────────────
  static const Color primary       = Color(0xFF5AACDD);
  static const Color primaryDark   = Color(0xFF3A8FBF);
  static const Color primaryLight  = Color(0xFFD6EEFA);

  // ─── BACKGROUND & SURFACE ─────────────────────────────────────
  static const Color bgPrimary     = Color(0xFFFAF9F9);
  static const Color bgSecondary   = Color(0xFFE6F1FB);
  static const Color bgPage        = Color(0xFFFAF9F9);
  static const Color bgCard        = Color(0xFFFDFDFD);
  static const Color bgWhite       = Color(0xFFFFFFFF);
  static const Color white         = Color(0xFFFFFFFF);

  // ─── TEXT ─────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF222222);
  static const Color textSecondary = Color(0xFF888888);
  static const Color textMuted     = Color(0xFF555555);
  static const Color textSuccess   = Color(0xFF2E7D32);
  static const Color textDanger    = Color(0xFFC62828);
  static const Color textDark      = Color(0xFF222222);
  static const Color textGrey      = Color(0xFF888888);

  // ─── BORDER & DIVIDER ────────────────────────────────────────
  static const Color borderCard    = Color(0xFFE4E4E4);
  static const Color borderInput   = Color(0xFFC8C6C6);
  static const Color divider       = Color(0xFFE4E4E4);

  // ─── STATUS / SEMANTIC ───────────────────────────────────────
  static const Color success       = Color(0xFF4CAF50);
  static const Color successGreen  = Color(0xFF4CAF50);
  static const Color warning       = Color(0xFFFFA500);
  static const Color error         = Color(0xFFE53935);
  static const Color deleteRed     = Color(0xFFE53935);
  static const Color danger        = Color(0xFFE53935);
  static const Color info          = Color(0xFF5AACDD);

  // ─── STATUS WORKFLOW ──────────────────────────────────────────
  static const Color statusWaiting  = Color(0xFFFFA500);
  static const Color statusProcess  = Color(0xFF5AACDD);
  static const Color statusDone     = Color(0xFF4CAF50);
  static const Color statusRejected = Color(0xFFE53935);

  // ─── ICON ────────────────────────────────────────────────────
  static const Color iconGrey       = Color(0xFF888888);

  // ─── CHIPS ───────────────────────────────────────────────────
  static const Color chipDefault     = Color(0xFFEDF2F8);
  static const Color chipDefaultText = Color(0xFF3A8FBF);
  static const Color chipActive      = Color(0xFF5AACDD);
  static const Color chipActiveText  = Color(0xFFFFFFFF);

  // ─── BADGES ──────────────────────────────────────────────────
  static const Color badgeGreenBg   = Color(0xFFE8F5EE);
  static const Color badgeGreenText = Color(0xFF2E7D32);
  static const Color badgeAmberBg   = Color(0xFFFEF3C7);
  static const Color badgeAmberText = Color(0xFFB45309);
  static const Color badgeRedBg     = Color(0xFFFCEBEB);
  static const Color badgeRedText   = Color(0xFFC62828);
  static const Color badgeBlueBg    = Color(0xFFE6F1FB);
  static const Color badgeBlueText  = Color(0xFF1565C0);

  // ─── METRIC / CHART ──────────────────────────────────────────
  static const Color metricAccentBg     = Color(0xFFE6F1FB);
  static const Color metricAccentBorder = Color(0xFF90CAF9);
  static const Color barGreen           = Color(0xFF4CAF50);
  static const Color barAmber           = Color(0xFFFFA500);
  static const Color barRed             = Color(0xFFE53935);
  static const Color dotLokasi          = Color(0xFF5AACDD);

  // ─── SIDEBAR (Admin) ─────────────────────────────────────────
  static const Color sidebarBg         = Color(0xFF1B3A5C);
  static const Color sidebarActive     = Color(0xFF2A5A8A);
  static const Color sidebarText       = Color(0xFFA8C8E8);
  static const Color sidebarTextActive = Color(0xFFFFFFFF);

  // ─── ADMIN SURFACES ──────────────────────────────────────────
  static const Color adminBg             = Color(0xFFF4F6F8);
  static const Color adminSurface        = Color(0xFFFDFDFD);
  static const Color adminPrimary        = Color(0xFF5AACDD);
  static const Color adminPrimaryLight   = Color(0xFF7EC0E6);
  static const Color adminPrimarySurface = Color(0xFFE6F1FB);
  static const Color adminSuccess        = Color(0xFF4CAF50);
  static const Color adminSuccessSurface = Color(0xFFE8F5EE);
  static const Color adminWarning        = Color(0xFFFFA500);
  static const Color adminWarningSurface = Color(0xFFFEF3C7);
  static const Color adminDanger         = Color(0xFFE53935);
  static const Color adminDangerSurface  = Color(0xFFFCEBEB);
  static const Color adminInfo           = Color(0xFF5AACDD);
  static const Color adminInfoSurface    = Color(0xFFE6F1FB);
  static const Color adminBorder         = Color(0xFFE4E4E4);
  static const Color adminTextPrimary    = Color(0xFF222222);
  static const Color adminTextSecondary  = Color(0xFF888888);
  static const Color adminTextHint       = Color(0xFFAAAAAA);

  // ─── NAVIGATION ──────────────────────────────────────────────
  static const Color navBg   = Color(0xFFE6F1FB);
  static const Color appBar  = Color(0xFFFDFDFD);
  static const Color appBarText = Color(0xFF222222);

  // ─── ALIASES (backward compat) ────────────────────────────────
  static const Color background = bgPrimary;
  static const Color accent     = primary;
  static const Color blue       = primary;
  static const Color blueDark   = primaryDark;
  static const Color blueLight  = primaryLight;
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bgPrimary,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.bgSecondary,
      surface: AppColors.bgCard,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0.5,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.divider, width: 0.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.divider, width: 0.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.primary, width: 1),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.bgCard,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.borderCard, width: 0.5),
      ),
    ),
  );
}
