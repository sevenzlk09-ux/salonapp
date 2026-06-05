import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_radius.dart';
import 'app_typography.dart';
import 'app_spacing.dart';

/// EliteCutsTheme — Elite Cuts Design System
///
/// Assembles all design tokens into a single Material 3 ThemeData.
///
/// Key decisions:
///
/// 1. DARK ONLY — The splash is definitively dark. The luxury aesthetic lives
///    in the dark background / gold contrast. No light theme is generated.
///    Adding one later is straightforward but not needed now.
///
/// 2. COLOUR SCHEME — We use ColorScheme.dark() with manual overrides rather
///    than fromSeed(), because fromSeed() generates a tonal palette that will
///    not match our hand-crafted gold system. We need exact control.
///
/// 3. SURFACE COLOURS — Material 3 uses surface/surfaceVariant/surfaceContainer.
///    We map our background tokens to these slots so all M3 components
///    (BottomSheet, Card, Dialog, NavigationBar) automatically use our palette.
///
/// 4. TEXT THEME — We inject our full Google Fonts text theme so every
///    Text widget that uses Theme.of(context).textTheme automatically gets
///    Playfair Display / Jost without needing to specify the font.
///
/// 5. COMPONENT THEMES — Pre-configured so no screen needs to re-specify
///    padding, shape, or colour on individual widgets.

abstract final class EliteCutsTheme {
  static ThemeData get dark {
    final colorScheme = const ColorScheme.dark(
      // Primary = Gold (CTAs, active states, highlights)
      primary: AppColors.goldLight,
      onPrimary: AppColors.backgroundDark,
      primaryContainer: AppColors.goldSubtle,
      onPrimaryContainer: AppColors.goldLight,

      // Secondary = muted gold (secondary actions, chips)
      secondary: AppColors.goldMuted,
      onSecondary: AppColors.backgroundDark,
      secondaryContainer: AppColors.goldSubtle,
      onSecondaryContainer: AppColors.goldMuted,

      // Tertiary = white60 (tertiary labels)
      tertiary: AppColors.white60,
      onTertiary: AppColors.backgroundDark,

      // Error
      error: AppColors.error,
      onError: AppColors.white,

      // Surfaces
      surface: AppColors.backgroundBase,
      onSurface: AppColors.white,
      surfaceContainerHighest: AppColors.backgroundSheet,
      surfaceContainerHigh: AppColors.backgroundCard,
      surfaceContainer: AppColors.backgroundCard,
      surfaceContainerLow: AppColors.backgroundBase,
      surfaceContainerLowest: AppColors.backgroundDark,

      // Outline
      outline: AppColors.white10,
      outlineVariant: AppColors.goldMuted,

      // Inverse
      inverseSurface: AppColors.white,
      onInverseSurface: AppColors.backgroundDark,
      inversePrimary: AppColors.goldDark,

      // Scrim
      scrim: AppColors.backgroundDark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.backgroundDark,

      // ── Text theme ──────────────────────────────────────────────────────────
      textTheme: GoogleFonts.jostTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: AppTypography.displayLarge,
        displayMedium: AppTypography.displayMedium,
        displaySmall: AppTypography.displaySmall,
        headlineLarge: AppTypography.headlineLarge,
        headlineMedium: AppTypography.headlineMedium,
        titleLarge: AppTypography.titleLarge,
        titleMedium: AppTypography.titleMedium,
        bodyLarge: AppTypography.bodyLarge,
        bodyMedium: AppTypography.bodyMedium,
        bodySmall: AppTypography.bodySmall,
        labelLarge: AppTypography.labelLarge,
        labelMedium: AppTypography.labelMedium,
        labelSmall: AppTypography.labelSmall,
      ),

      // ── AppBar ───────────────────────────────────────────────────────────────
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.backgroundDark,
        foregroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.titleLarge,
        iconTheme: const IconThemeData(color: AppColors.white, size: AppSpacing.iconSize),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: AppColors.backgroundDark,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      ),

      // ── Card ─────────────────────────────────────────────────────────────────
      cardTheme: CardThemeData(
        color: AppColors.backgroundCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.radiusLg,
          side: const BorderSide(color: AppColors.white10, width: 0.5),
        ),
      ),

      // ── Elevated Button (primary CTA — gold background, dark text) ──────────
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.goldLight,
          foregroundColor: AppColors.backgroundDark,
          disabledBackgroundColor: AppColors.goldDark,
          disabledForegroundColor: AppColors.white30,
          minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
          elevation: 0,
          textStyle: AppTypography.buttonLarge,
        ),
      ),

      // ── Outlined Button (secondary — gold border, gold text) ─────────────────
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.goldLight,
          disabledForegroundColor: AppColors.white30,
          minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
          side: const BorderSide(color: AppColors.goldLight, width: 1.0),
          textStyle: AppTypography.buttonLarge.copyWith(color: AppColors.goldLight),
        ),
      ),

      // ── Text Button (tertiary — minimal, ghost) ───────────────────────────────
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.goldMuted,
          textStyle: AppTypography.labelLarge,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
        ),
      ),

      // ── Input / TextField ─────────────────────────────────────────────────────
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.backgroundCard,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        hintStyle: AppTypography.bodyMedium,
        labelStyle: AppTypography.labelMedium,
        prefixIconColor: AppColors.white30,
        suffixIconColor: AppColors.white30,
        border: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: const BorderSide(color: AppColors.white10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: const BorderSide(color: AppColors.white10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: const BorderSide(color: AppColors.goldLight, width: 1.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: const BorderSide(color: AppColors.error, width: 1.0),
        ),
      ),

      // ── Bottom Navigation Bar ────────────────────────────────────────────────
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.backgroundCard,
        indicatorColor: AppColors.goldSubtle,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppColors.goldLight, size: AppSpacing.iconSize);
          }
          return const IconThemeData(color: AppColors.white30, size: AppSpacing.iconSize);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppTypography.labelMedium.copyWith(color: AppColors.goldLight);
          }
          return AppTypography.labelMedium;
        }),
        elevation: 0,
        height: 64,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),

      // ── Bottom Sheet ─────────────────────────────────────────────────────────
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.backgroundSheet,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusTopXxl),
        elevation: 0,
        dragHandleColor: AppColors.white30,
        dragHandleSize: Size(40, 4),
      ),

      // ── Dialog ───────────────────────────────────────────────────────────────
      dialogTheme: const DialogThemeData(
        backgroundColor: AppColors.backgroundSheet,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusXl),
        elevation: 0,
        titleTextStyle: TextStyle(
          color: AppColors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),

      // ── Chip ─────────────────────────────────────────────────────────────────
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.backgroundCard,
        selectedColor: AppColors.goldSubtle,
        disabledColor: AppColors.backgroundCard,
        labelStyle: AppTypography.labelMedium,
        side: const BorderSide(color: AppColors.white10),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusSm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
      ),

      // ── Divider ──────────────────────────────────────────────────────────────
      dividerTheme: const DividerThemeData(
        color: AppColors.white10,
        thickness: AppSpacing.dividerThickness,
        space: 0,
      ),

      // ── Icon ────────────────────────────────────────────────────────────────
      iconTheme: const IconThemeData(
        color: AppColors.white,
        size: AppSpacing.iconSize,
      ),

      // ── List Tile ─────────────────────────────────────────────────────────
      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        textColor: AppColors.white,
        iconColor: AppColors.white60,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPaddingH),
        minVerticalPadding: AppSpacing.md,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
      ),

      // ── Snack Bar ─────────────────────────────────────────────────────────
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.backgroundSheet,
        contentTextStyle: AppTypography.bodyMedium,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),

      // ── Progress Indicator ───────────────────────────────────────────────
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.goldLight,
      ),

      // ── Switch ───────────────────────────────────────────────────────────
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.goldLight;
          return AppColors.white30;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return AppColors.goldSubtle;
          return AppColors.white10;
        }),
      ),
    );
  }
}
