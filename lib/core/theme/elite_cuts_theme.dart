import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_radius.dart';
import 'app_typography.dart';
import 'app_spacing.dart';

/// EliteCutsTheme — Elite Cuts Design System
///
/// Configured to support dynamic Dark and Light Material 3 theme modes.
abstract final class EliteCutsTheme {
  static ThemeData get dark {
    final colorScheme = ColorScheme.dark(
      primary: AppColors.goldLight,
      onPrimary: AppColors.backgroundDark,
      primaryContainer: AppColors.goldSubtle,
      onPrimaryContainer: AppColors.goldLight,
      secondary: AppColors.goldMuted,
      onSecondary: AppColors.backgroundDark,
      secondaryContainer: AppColors.goldSubtle,
      onSecondaryContainer: AppColors.goldMuted,
      tertiary: AppColors.white60,
      onTertiary: AppColors.backgroundDark,
      error: AppColors.error,
      onError: AppColors.white,
      surface: AppColors.backgroundBase,
      onSurface: AppColors.white,
      surfaceContainerHighest: AppColors.backgroundSheet,
      surfaceContainerHigh: AppColors.backgroundCard,
      surfaceContainer: AppColors.backgroundCard,
      surfaceContainerLow: AppColors.backgroundBase,
      surfaceContainerLowest: AppColors.backgroundDark,
      outline: AppColors.white10,
      outlineVariant: AppColors.goldMuted,
      inverseSurface: AppColors.white,
      onInverseSurface: AppColors.backgroundDark,
      inversePrimary: AppColors.goldDark,
      scrim: AppColors.backgroundDark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.backgroundDark,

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

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.backgroundDark,
        foregroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.titleLarge,
        iconTheme: IconThemeData(color: AppColors.white, size: AppSpacing.iconSize),
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: AppColors.splashBackground,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      ),

      cardTheme: CardThemeData(
        color: AppColors.backgroundCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.radiusLg,
          side: BorderSide(color: AppColors.white10, width: 0.5),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.goldLight,
          foregroundColor: const Color(0xFF0B0B0B),
          disabledBackgroundColor: AppColors.goldDark,
          disabledForegroundColor: AppColors.white30,
          minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
          elevation: 0,
          textStyle: AppTypography.buttonLarge,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.goldLight,
          disabledForegroundColor: AppColors.white30,
          minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
          side: BorderSide(color: AppColors.goldLight, width: 1.0),
          textStyle: AppTypography.buttonLarge.copyWith(color: AppColors.goldLight),
        ),
      ),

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
          borderSide: BorderSide(color: AppColors.white10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.white10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.goldLight, width: 1.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.error, width: 1.0),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.backgroundCard,
        indicatorColor: AppColors.goldSubtle,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: AppColors.goldLight, size: AppSpacing.iconSize);
          }
          return IconThemeData(color: AppColors.white30, size: AppSpacing.iconSize);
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

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.backgroundSheet,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusTopXxl),
        elevation: 0,
        dragHandleColor: AppColors.white30,
        dragHandleSize: const Size(40, 4),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.backgroundSheet,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusXl),
        elevation: 0,
        titleTextStyle: TextStyle(
          color: AppColors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.backgroundCard,
        selectedColor: AppColors.goldSubtle,
        disabledColor: AppColors.backgroundCard,
        labelStyle: AppTypography.labelMedium,
        side: BorderSide(color: AppColors.white10),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusSm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
      ),

      dividerTheme: DividerThemeData(
        color: AppColors.white10,
        thickness: AppSpacing.dividerThickness,
        space: 0,
      ),

      iconTheme: IconThemeData(
        color: AppColors.white,
        size: AppSpacing.iconSize,
      ),

      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        textColor: AppColors.white,
        iconColor: AppColors.white60,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPaddingH),
        minVerticalPadding: AppSpacing.md,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.backgroundSheet,
        contentTextStyle: AppTypography.bodyMedium,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.goldLight,
      ),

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

  static ThemeData get light {
    final colorScheme = ColorScheme.light(
      primary: AppColors.goldLight,
      onPrimary: AppColors.backgroundDark,
      primaryContainer: AppColors.goldSubtle,
      onPrimaryContainer: AppColors.goldLight,
      secondary: AppColors.goldMuted,
      onSecondary: AppColors.backgroundDark,
      secondaryContainer: AppColors.goldSubtle,
      onSecondaryContainer: AppColors.goldMuted,
      tertiary: AppColors.white60,
      onTertiary: AppColors.backgroundDark,
      error: AppColors.error,
      onError: AppColors.white,
      surface: AppColors.backgroundBase,
      onSurface: AppColors.white,
      surfaceContainerHighest: AppColors.backgroundSheet,
      surfaceContainerHigh: AppColors.backgroundCard,
      surfaceContainer: AppColors.backgroundCard,
      surfaceContainerLow: AppColors.backgroundBase,
      surfaceContainerLowest: AppColors.backgroundDark,
      outline: AppColors.white10,
      outlineVariant: AppColors.goldMuted,
      inverseSurface: AppColors.white,
      onInverseSurface: AppColors.backgroundDark,
      inversePrimary: AppColors.goldDark,
      scrim: AppColors.backgroundDark,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.backgroundDark,

      textTheme: GoogleFonts.jostTextTheme(ThemeData.light().textTheme).copyWith(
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

      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.backgroundDark,
        foregroundColor: AppColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: AppTypography.titleLarge,
        iconTheme: IconThemeData(color: AppColors.white, size: AppSpacing.iconSize),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
      ),

      cardTheme: CardThemeData(
        color: AppColors.backgroundCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.radiusLg,
          side: BorderSide(color: AppColors.white10, width: 0.5),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.goldLight,
          foregroundColor: const Color(0xFF0B0B0B),
          disabledBackgroundColor: AppColors.goldDark,
          disabledForegroundColor: AppColors.white30,
          minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
          elevation: 0,
          textStyle: AppTypography.buttonLarge,
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.goldLight,
          disabledForegroundColor: AppColors.white30,
          minimumSize: const Size(double.infinity, AppSpacing.buttonHeight),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
          side: BorderSide(color: AppColors.goldLight, width: 1.0),
          textStyle: AppTypography.buttonLarge.copyWith(color: AppColors.goldLight),
        ),
      ),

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
          borderSide: BorderSide(color: AppColors.white10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.white10),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.goldLight, width: 1.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.radiusMd,
          borderSide: BorderSide(color: AppColors.error, width: 1.0),
        ),
      ),

      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.backgroundCard,
        indicatorColor: AppColors.goldSubtle,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: AppColors.goldLight, size: AppSpacing.iconSize);
          }
          return IconThemeData(color: AppColors.white30, size: AppSpacing.iconSize);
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

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.backgroundSheet,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusTopXxl),
        elevation: 0,
        dragHandleColor: AppColors.white30,
        dragHandleSize: const Size(40, 4),
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.backgroundSheet,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusXl),
        elevation: 0,
        titleTextStyle: TextStyle(
          color: AppColors.white,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: AppColors.backgroundCard,
        selectedColor: AppColors.goldSubtle,
        disabledColor: AppColors.backgroundCard,
        labelStyle: AppTypography.labelMedium,
        side: BorderSide(color: AppColors.white10),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusSm),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
      ),

      dividerTheme: DividerThemeData(
        color: AppColors.white10,
        thickness: AppSpacing.dividerThickness,
        space: 0,
      ),

      iconTheme: IconThemeData(
        color: AppColors.white,
        size: AppSpacing.iconSize,
      ),

      listTileTheme: ListTileThemeData(
        tileColor: Colors.transparent,
        textColor: AppColors.white,
        iconColor: AppColors.white60,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenPaddingH),
        minVerticalPadding: AppSpacing.md,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.backgroundSheet,
        contentTextStyle: AppTypography.bodyMedium,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.radiusMd),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: AppColors.goldLight,
      ),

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
