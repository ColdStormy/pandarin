import 'package:flutter/material.dart';

import '../session.dart';
import 'tokens.dart';

/// Fonts: Inter for UI, Noto Sans SC / Noto Serif SC for Simplified hanzi.
/// They are bundled from fonts/, the Chinese ones with common characters only.
abstract final class AppText {
  static const latinFamily = 'Inter';
  static const hanziFamily = 'Noto Sans SC';

  /// For hanzi inside text set in another family.
  static const fallback = [hanziFamily];

  /// Tags hanzi as Simplified Chinese so the platform picks the right glyphs.
  static const zhHans = Locale('zh', 'Hans');

  static TextStyle _style(
    String family,
    double size,
    FontWeight weight, {
    Color color = AppColors.text,
    double? letterSpacing,
    double? height,
    Locale? locale,
  }) {
    return TextStyle(
      fontFamily: family,
      fontFamilyFallback: fallback,
      fontSize: size,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      locale: locale,
    );
  }

  static TextStyle inter(double size, FontWeight weight,
          {Color color = AppColors.text, double? letterSpacing}) =>
      _style(latinFamily, size, weight, color: color, letterSpacing: letterSpacing);

  static TextStyle get headline =>
      inter(26, FontWeight.w700, letterSpacing: -0.26);
  static TextStyle get pageTitle => inter(20, FontWeight.w700);
  static TextStyle get sectionTitle => inter(16, FontWeight.w600);
  static TextStyle get input => inter(16, FontWeight.w400);
  static TextStyle get body => inter(15, FontWeight.w400);
  static TextStyle get cell => inter(15, FontWeight.w500);
  static TextStyle get bodySecondary =>
      inter(14, FontWeight.w400, color: AppColors.muted);
  static TextStyle get caption =>
      inter(13, FontWeight.w400, color: AppColors.muted);
  static TextStyle get label =>
      inter(12, FontWeight.w600, color: AppColors.muted);
  static TextStyle get labelCaps =>
      inter(12, FontWeight.w600, color: AppColors.muted, letterSpacing: 0.72);
  static TextStyle get tableHeader => inter(12, FontWeight.w600,
      color: AppColors.textSecondary, letterSpacing: 0.48);
  static TextStyle get button => inter(16, FontWeight.w600);
  static TextStyle get buttonLarge => inter(17, FontWeight.w600);

  /// Hanzi text. [serif] is the large prompt on the learning card (Noto Serif SC, 600).
  static TextStyle hanzi(double size,
          {FontWeight weight = FontWeight.w500,
          bool serif = false,
          Color color = AppColors.text,
          double? letterSpacing}) =>
      _style(serif ? 'Noto Serif SC' : hanziFamily, size,
          serif ? FontWeight.w600 : weight,
          color: color, letterSpacing: letterSpacing, locale: zhHans);

  /// Text in language [l]: hanzi in Noto Sans SC, Latin in Inter.
  static TextStyle forLang(Lang l, double size, FontWeight weight) =>
      l == Lang.hanzi ? hanzi(size, weight: weight) : inter(size, weight);
}

/// Extra button looks on top of the themed defaults.
abstract final class AppButtons {
  static final large = FilledButton.styleFrom(
    minimumSize: const Size.fromHeight(AppSize.buttonLarge),
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.buttonLarge)),
    textStyle: AppText.buttonLarge,
  );

  static final destructive =
      FilledButton.styleFrom(backgroundColor: AppColors.destructive);
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary).copyWith(
    primary: AppColors.primary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.primaryTint,
    onPrimaryContainer: AppColors.primary,
    surface: AppColors.surface,
    onSurface: AppColors.text,
    onSurfaceVariant: AppColors.muted,
    outline: AppColors.inputBorder,
    outlineVariant: AppColors.border,
    error: AppColors.error,
    onError: Colors.white,
    errorContainer: AppColors.errorTint,
    onErrorContainer: AppColors.errorText,
  );

  OutlineInputBorder outline(Color c, double w) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.input),
        borderSide: BorderSide(color: c, width: w),
      );

  final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.button));
  const buttonSize = Size(0, AppSize.button);

  return ThemeData(
    useMaterial3: true,
    fontFamily: AppText.latinFamily,
    fontFamilyFallback: AppText.fallback,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: TextTheme(
      bodyLarge: AppText.input,
      bodyMedium: AppText.body,
      bodySmall: AppText.caption,
      titleLarge: AppText.pageTitle,
      titleMedium: AppText.sectionTitle,
      labelLarge: AppText.button,
      labelSmall: AppText.label,
      headlineSmall: AppText.headline,
    ),
    appBarTheme: AppBarThemeData(
      toolbarHeight: AppSize.appBar,
      backgroundColor: AppColors.background,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: AppSpace.xs,
      titleTextStyle: AppText.pageTitle,
      iconTheme: const IconThemeData(color: AppColors.text, size: 24),
    ),
    // Chevron instead of the platform arrow on every automatic back button.
    actionIconTheme: ActionIconThemeData(
      backButtonIconBuilder: (_) => const Icon(Icons.chevron_left, size: 28),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      constraints: const BoxConstraints(minHeight: AppSize.input),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: AppSpace.s14, vertical: AppSpace.s14),
      hintStyle: AppText.input.copyWith(color: AppColors.placeholder),
      border: outline(AppColors.inputBorder, 1.5),
      enabledBorder: outline(AppColors.inputBorder, 1.5),
      focusedBorder: outline(AppColors.primary, 2),
      errorBorder: outline(AppColors.error, 1.5),
      focusedErrorBorder: outline(AppColors.error, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
        disabledForegroundColor: Colors.white,
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: AppText.button,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.text,
        side: const BorderSide(color: AppColors.inputBorder, width: 1.5),
        minimumSize: buttonSize,
        shape: buttonShape,
        textStyle: AppText.button,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size(AppSize.touch, AppSize.touch),
        shape: const StadiumBorder(),
        textStyle: AppText.button,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(
        minimumSize: const Size.square(AppSize.iconButton),
        foregroundColor: AppColors.text,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: const StadiumBorder(),
      extendedSizeConstraints:
          const BoxConstraints.tightFor(height: AppSize.fab),
      extendedPadding: const EdgeInsetsDirectional.fromSTEB(18, 0, 22, 0),
      extendedIconLabelSpacing: AppSpace.s,
      extendedTextStyle: AppText.button,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(AppSpace.xxl),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.dialog)),
      titleTextStyle: AppText.pageTitle,
      contentTextStyle: AppText.body.copyWith(color: AppColors.textSecondary),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: AppColors.primary,
      linearTrackColor: AppColors.progressTrack,
      linearMinHeight: 8,
      borderRadius: BorderRadius.circular(4),
    ),
    dividerTheme: const DividerThemeData(
        color: AppColors.border, thickness: 1, space: 1),
  );
}
