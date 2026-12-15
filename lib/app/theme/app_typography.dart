import 'package:flutter/material.dart';

abstract final class AppFonts {
  static const sans = 'Sora';
  static const mono = 'JetBrainsMono';
  static const monoFallback = ['monospace', 'Courier'];

  /// Learners must see `>=` and `!=` exactly as they type them, so the
  /// programming ligatures of JetBrains Mono stay off.
  static const codeFeatures = [
    FontFeature.disable('calt'),
    FontFeature.disable('liga'),
  ];
}

/// Type scale of the design system. Styles carry no colour; the theme's text
/// colour (or a `copyWith`) decides it. Each one states its letter spacing, or
/// it would inherit Material's: in the editor that shifts the wrapped lines
/// away from their numbers.
abstract final class AppText {
  static const display = TextStyle(
      fontFamily: AppFonts.sans,
      fontSize: 30,
      height: 36 / 30,
      fontWeight: FontWeight.w700,
      letterSpacing: -.5);
  static const title = TextStyle(
      fontFamily: AppFonts.sans,
      fontSize: 22,
      height: 28 / 22,
      fontWeight: FontWeight.w700,
      letterSpacing: -.2);
  static const heading = TextStyle(
      fontFamily: AppFonts.sans,
      fontSize: 17,
      height: 24 / 17,
      fontWeight: FontWeight.w600,
      letterSpacing: 0);
  static const body = TextStyle(
      fontFamily: AppFonts.sans,
      fontSize: 15,
      height: 22 / 15,
      fontWeight: FontWeight.w400,
      letterSpacing: 0);
  static const label = TextStyle(
      fontFamily: AppFonts.sans,
      fontSize: 14,
      height: 20 / 14,
      fontWeight: FontWeight.w600,
      letterSpacing: 0);
  static const caption = TextStyle(
      fontFamily: AppFonts.sans,
      fontSize: 12,
      height: 16 / 12,
      fontWeight: FontWeight.w500,
      letterSpacing: 0);

  /// Always rendered in capitals.
  static const overline = TextStyle(
      fontFamily: AppFonts.sans,
      fontSize: 11,
      height: 14 / 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1);
  static const code = TextStyle(
      fontFamily: AppFonts.mono,
      fontFamilyFallback: AppFonts.monoFallback,
      fontFeatures: AppFonts.codeFeatures,
      fontSize: 14,
      height: 22 / 14,
      fontWeight: FontWeight.w400,
      letterSpacing: 0);
  static const codeSmall = TextStyle(
      fontFamily: AppFonts.mono,
      fontFamilyFallback: AppFonts.monoFallback,
      fontFeatures: AppFonts.codeFeatures,
      fontSize: 12,
      height: 18 / 12,
      fontWeight: FontWeight.w400,
      letterSpacing: 0);
}
