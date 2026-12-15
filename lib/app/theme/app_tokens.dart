import 'package:flutter/material.dart';

/// Design tokens of the Luminthor design system, one set per theme.
///
/// Every colour in the app comes from here. `volt` is the brand's lightning:
/// it only fills the main action, the learner's progress and the active tab,
/// always with [onVolt] on top. Yellow text or icons use [voltText], which is
/// darkened in the light theme to keep a 4.5:1 contrast.
@immutable
class AppTokens {
  final bool isDark;

  // Surfaces, from the screen background up to pressed/locked elements.
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color surface3;
  final Color line;
  final Color lineStrong;

  // Text and icons.
  final Color ink;
  final Color inkMuted;
  final Color inkSubtle;

  // Brand.
  final Color volt;
  final Color voltPress;
  final Color onVolt;
  final Color voltText;
  final Color voltSoft;

  // Status, always paired with an icon or a word.
  final Color success;
  final Color successSoft;
  final Color danger;
  final Color dangerSoft;
  final Color info;

  // Liquid glass.
  final Color glassFill;

  /// Denser fill for glass that carries text to read, such as the console.
  final Color glassPanel;
  final Color glassTintVolt;
  final Color glassRing;
  final Color glassHighlight;
  final Color glassGlow;
  final Color glassShadow;

  // Solid step under raised neutral elements.
  final Color pressNeutral;
  final Color focus;

  // Lumi syntax, 4.5:1 over [surface].
  final Color synKeyword;
  final Color synString;
  final Color synNumber;
  final Color synFunction;
  final Color synType;
  final Color synComment;

  const AppTokens._({
    required this.isDark,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.inkMuted,
    required this.inkSubtle,
    required this.volt,
    required this.voltPress,
    required this.onVolt,
    required this.voltText,
    required this.voltSoft,
    required this.success,
    required this.successSoft,
    required this.danger,
    required this.dangerSoft,
    required this.info,
    required this.glassFill,
    required this.glassPanel,
    required this.glassTintVolt,
    required this.glassRing,
    required this.glassHighlight,
    required this.glassGlow,
    required this.glassShadow,
    required this.pressNeutral,
    required this.focus,
    required this.synKeyword,
    required this.synString,
    required this.synNumber,
    required this.synFunction,
    required this.synType,
    required this.synComment,
  });

  static const dark = AppTokens._(
    isDark: true,
    bg: Color(0xFF0B0B0C),
    surface: Color(0xFF151517),
    surface2: Color(0xFF1E1E22),
    surface3: Color(0xFF28282E),
    line: Color(0xFF2C2C32),
    lineStrong: Color(0xFF6A6A74),
    ink: Color(0xFFF5F5F2),
    inkMuted: Color(0xFFA3A3AA),
    inkSubtle: Color(0xFF80808A),
    volt: Color(0xFFFFD60A),
    voltPress: Color(0xFFC9A800),
    onVolt: Color(0xFF0B0B0C),
    voltText: Color(0xFFFFD60A),
    voltSoft: Color(0xFF2E2A10),
    success: Color(0xFF3DDC97),
    successSoft: Color(0xFF0F2E21),
    danger: Color(0xFFFF7A6B),
    dangerSoft: Color(0xFF331713),
    info: Color(0xFF7CB8FF),
    glassFill: Color(0xB8151517),
    glassPanel: Color(0xD11B1B1F),
    glassTintVolt: Color(0x29FFD60A),
    glassRing: Color(0x26FFFFFF),
    glassHighlight: Color(0x80FFFFFF),
    glassGlow: Color(0x1FFFFFFF),
    glassShadow: Color(0x66000000),
    pressNeutral: Color(0xFF000000),
    focus: Color(0xFFFFD60A),
    synKeyword: Color(0xFFFFD60A),
    synString: Color(0xFF7EE0A1),
    synNumber: Color(0xFFFFA45C),
    synFunction: Color(0xFF8EC5FF),
    synType: Color(0xFFD4B3FF),
    synComment: Color(0xFF83838D),
  );

  static const light = AppTokens._(
    isDark: false,
    bg: Color(0xFFF7F7F3),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFEFEFE9),
    surface3: Color(0xFFE3E3DC),
    line: Color(0xFFE2E2DA),
    lineStrong: Color(0xFF8C8C93),
    ink: Color(0xFF0B0B0C),
    inkMuted: Color(0xFF55555C),
    inkSubtle: Color(0xFF76767E),
    volt: Color(0xFFFFD60A),
    voltPress: Color(0xFFD4B000),
    onVolt: Color(0xFF0B0B0C),
    voltText: Color(0xFF7A5C00),
    voltSoft: Color(0xFFFFF4BF),
    success: Color(0xFF0E7A4F),
    successSoft: Color(0xFFDCF5E8),
    danger: Color(0xFFC2321F),
    dangerSoft: Color(0xFFFDE3DF),
    info: Color(0xFF1F5FB0),
    glassFill: Color(0xADFFFFFF),
    glassPanel: Color(0xD9FAFAF7),
    glassTintVolt: Color(0x38FFD60A),
    glassRing: Color(0x1A0B0B0C),
    glassHighlight: Color(0xE6FFFFFF),
    glassGlow: Color(0x80FFFFFF),
    glassShadow: Color(0x1F0B0B0C),
    pressNeutral: Color(0xFFCFCFC6),
    focus: Color(0xFF0B0B0C),
    synKeyword: Color(0xFF8A5A00),
    synString: Color(0xFF1C7C44),
    synNumber: Color(0xFFB04A0C),
    synFunction: Color(0xFF1F5FB0),
    synType: Color(0xFF6B3FA0),
    synComment: Color(0xFF6E6E76),
  );

  static AppTokens of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;
}

extension AppTokensContext on BuildContext {
  AppTokens get tokens => AppTokens.of(this);
}

abstract final class AppSpace {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 24;
  static const double s6 = 32;
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 14;
  static const double lg = 22;
  static const double pill = 999;
}

/// Depth comes from a solid step under the element, not from blurred shadows:
/// pressing pushes the element down by [AppPress.depth] and hides the step.
abstract final class AppPress {
  static const double depth = 4;
  static const duration = Duration(milliseconds: 80);
}
