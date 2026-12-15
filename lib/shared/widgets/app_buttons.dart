import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/shared/widgets/press_surface.dart';

enum AppButtonKind {
  /// The screen's main action. Use it once per screen.
  primary,
  secondary,

  /// Moves on after a correct answer.
  success,
}

/// Raised button of the design system.
class AppButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final AppButtonKind kind;

  /// 40px instead of 48px, for app bars and cards.
  final bool small;

  /// Replaces the icon with a spinner and ignores taps.
  final bool busy;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = AppButtonKind.primary,
    this.small = false,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final enabled = onPressed != null || busy;
    final (background, foreground, step) = switch (kind) {
      _ when !enabled => (t.surface3, t.inkMuted, t.surface3),
      AppButtonKind.primary => (t.volt, t.onVolt, t.voltPress),
      AppButtonKind.secondary => (t.surface, t.ink, t.pressNeutral),
      AppButtonKind.success => (t.success, t.surface, t.lineStrong),
    };
    final icon = this.icon;
    return PressSurface(
      onTap: busy ? null : onPressed,
      color: background,
      stepColor: step,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: kind == AppButtonKind.secondary && enabled
            ? BorderSide(color: t.lineStrong, width: 1.5)
            : BorderSide.none,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: small ? 40 : 48),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: small ? 14 : 20),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (busy)
                SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: foreground),
                )
              else if (icon != null)
                Icon(icon, size: small ? 16 : 18, color: foreground),
              if (busy || icon != null) SizedBox(width: small ? 6 : 8),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(label,
                      textAlign: TextAlign.center,
                      style: AppText.label.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .2)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Floating "new" button.
class AppFab extends StatelessWidget {
  final String tooltip;
  final VoidCallback onPressed;

  const AppFab({super.key, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Tooltip(
      message: tooltip,
      child: PressSurface(
        onTap: onPressed,
        color: t.volt,
        stepColor: t.voltPress,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: SizedBox.square(
            dimension: 60, child: Icon(AppIcons.plus, color: t.onVolt)),
      ),
    );
  }
}

/// Square icon button on a tinted tile, used beside screen titles.
class AppTileButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const AppTileButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: t.surface2,
        foregroundColor: t.ink,
        disabledBackgroundColor: t.surface2,
        disabledForegroundColor: t.inkMuted,
        // The tile is the whole 44px target, so it lines up with the cards.
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      icon: Icon(icon),
    );
  }
}
