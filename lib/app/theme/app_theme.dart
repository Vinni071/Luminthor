import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';

abstract final class AppTheme {
  /// Built once: rebuilding ThemeData on every app rebuild is wasted work
  /// and breaks identity checks used by theme animations.
  static final ThemeData lightTheme = _build(AppTokens.light);
  static final ThemeData darkTheme = _build(AppTokens.dark);

  static ThemeData _build(AppTokens t) {
    final brightness = t.isDark ? Brightness.dark : Brightness.light;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: t.volt,
      onPrimary: t.onVolt,
      primaryContainer: t.voltSoft,
      onPrimaryContainer: t.voltText,
      secondary: t.voltText,
      onSecondary: t.surface,
      secondaryContainer: t.surface3,
      onSecondaryContainer: t.ink,
      tertiary: t.info,
      onTertiary: t.surface,
      error: t.danger,
      onError: t.surface,
      errorContainer: t.dangerSoft,
      onErrorContainer: t.ink,
      surface: t.surface,
      onSurface: t.ink,
      onSurfaceVariant: t.inkMuted,
      surfaceContainerLowest: t.bg,
      surfaceContainerLow: t.surface,
      surfaceContainer: t.surface,
      surfaceContainerHigh: t.surface2,
      surfaceContainerHighest: t.surface3,
      outline: t.lineStrong,
      outlineVariant: t.line,
      surfaceTint: Colors.transparent,
      shadow: Colors.black,
    );
    final text = const TextTheme(
      displaySmall: AppText.display,
      headlineMedium: AppText.display,
      headlineSmall: AppText.title,
      titleLarge: AppText.title,
      titleMedium: AppText.heading,
      titleSmall: AppText.label,
      bodyLarge: AppText.body,
      bodyMedium: AppText.body,
      bodySmall: AppText.caption,
      labelLarge: AppText.label,
      labelMedium: AppText.caption,
      labelSmall: AppText.caption,
    ).apply(bodyColor: t.ink, displayColor: t.ink);
    final control = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md));
    OutlineInputBorder field(Color color, [double width = 1.5]) =>
        OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            borderSide: BorderSide(color: color, width: width));

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      fontFamily: AppFonts.sans,
      textTheme: text,
      scaffoldBackgroundColor: t.bg,
      iconTheme: IconThemeData(color: t.ink, size: 20),
      splashFactory: NoSplash.splashFactory,
      highlightColor: t.ink.withValues(alpha: .06),
      hoverColor: t.ink.withValues(alpha: .04),
      focusColor: t.ink.withValues(alpha: .08),
      dividerTheme: DividerThemeData(color: t.line, thickness: 1, space: 1),
      cardTheme: CardThemeData(
        color: t.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: t.line),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: t.voltText,
        selectionColor: t.volt.withValues(alpha: t.isDark ? .28 : .45),
        selectionHandleColor: t.voltText,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: t.volt,
          foregroundColor: t.onVolt,
          minimumSize: const Size(64, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          textStyle: AppText.label,
          shape: control,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: t.ink,
          minimumSize: const Size(64, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          textStyle: AppText.label,
          side: BorderSide(color: t.lineStrong, width: 1.5),
          shape: control,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: t.voltText,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          textStyle: AppText.label,
          shape: control,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: t.ink,
          iconSize: 20,
          minimumSize: const Size(44, 44),
          shape: control,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.surface2,
        hintStyle: AppText.body.copyWith(color: t.inkMuted),
        labelStyle: AppText.body.copyWith(color: t.inkMuted),
        floatingLabelStyle: AppText.caption.copyWith(color: t.inkMuted),
        suffixStyle: AppText.body.copyWith(color: t.inkMuted),
        counterStyle: AppText.caption.copyWith(color: t.inkMuted),
        errorStyle: AppText.caption.copyWith(color: t.danger),
        errorMaxLines: 3,
        border: field(t.lineStrong),
        enabledBorder: field(t.lineStrong),
        focusedBorder: field(t.focus, 2),
        errorBorder: field(t.danger),
        focusedErrorBorder: field(t.danger, 2),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: AppText.title.copyWith(color: t.ink),
        contentTextStyle: AppText.body.copyWith(color: t.inkMuted),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: t.line),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        dragHandleColor: t.lineStrong,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: t.surface2,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        textStyle: AppText.label.copyWith(color: t.ink),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: t.lineStrong),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: t.surface3,
        contentTextStyle: AppText.label.copyWith(color: t.ink),
        actionTextColor: t.voltText,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(color: t.lineStrong),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
            color: t.ink, borderRadius: BorderRadius.circular(AppRadius.sm)),
        textStyle: AppText.caption.copyWith(color: t.bg),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: t.volt,
        linearTrackColor: t.surface3,
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 6,
        activeTrackColor: t.volt,
        inactiveTrackColor: t.surface3,
        thumbColor: t.volt,
        overlayColor: t.voltSoft,
        activeTickMarkColor: Colors.transparent,
        inactiveTickMarkColor: Colors.transparent,
        valueIndicatorColor: t.ink,
        valueIndicatorTextStyle: AppText.caption.copyWith(color: t.bg),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(t.lineStrong),
        radius: const Radius.circular(AppRadius.pill),
      ),
    );
  }
}
