import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/shared/widgets/liquid_glass.dart';

/// Flat card: surface, hairline border and large corners.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.s4),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final content = Padding(padding: padding, child: child);
    return Material(
      color: t.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(color: t.line),
      ),
      child: onTap == null
          ? content
          : Semantics(
              button: true, child: InkWell(onTap: onTap, child: content)),
    );
  }
}

/// Icon on a small tinted square.
class IconTile extends StatelessWidget {
  final IconData icon;
  final bool highlighted;
  final double size;

  const IconTile(this.icon,
      {super.key, this.highlighted = false, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: highlighted ? t.voltSoft : t.surface2,
        borderRadius: BorderRadius.circular(size * .28),
      ),
      child: Icon(icon,
          size: size * .5, color: highlighted ? t.voltText : t.inkMuted),
    );
  }
}

/// Arrow at the end of a row that opens something.
///
/// Its box is as narrow as the drawing, so it ends exactly at the padding of
/// the row instead of leaving the icon's blank sides there.
class RowChevron extends StatelessWidget {
  final double size;
  final Color? color;

  const RowChevron({super.key, this.size = 18, this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size / 3,
      height: size,
      child: OverflowBox(
        maxWidth: size,
        child: Icon(AppIcons.chevronRight,
            size: size, color: color ?? context.tokens.inkSubtle),
      ),
    );
  }
}

enum BadgeTone { neutral, volt, success, danger }

/// Small label for a category or a status. A status must carry an [icon].
class AppBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final BadgeTone tone;

  const AppBadge(this.label,
      {super.key, this.icon, this.tone = BadgeTone.neutral});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (background, foreground) = switch (tone) {
      BadgeTone.neutral => (t.surface2, t.inkMuted),
      BadgeTone.volt => (t.voltSoft, t.voltText),
      BadgeTone.success => (t.successSoft, t.success),
      BadgeTone.danger => (t.dangerSoft, t.danger),
    };
    return Container(
      constraints: const BoxConstraints(minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
          color: background, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 13, color: foreground),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(
                  color: foreground,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .3)),
        ),
      ]),
    );
  }
}

/// Filter chip. The selected one inverts the ink, keeping volt for actions.
class AppChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      // The chip is 34px tall; the touch target around it is 44px.
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Container(
            constraints: const BoxConstraints(minHeight: 34),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
                color: selected ? t.ink : t.surface2,
                borderRadius: BorderRadius.circular(AppRadius.pill)),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(label,
                  style: AppText.label
                      .copyWith(fontSize: 13, color: selected ? t.bg : t.ink)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Glass pill with a number, such as the learner's XP.
class StatPill extends StatelessWidget {
  final IconData icon;
  final String value;

  /// Spoken instead of the bare number and shown as a tooltip.
  final String label;
  final VoidCallback? onTap;

  const StatPill({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Tooltip(
      message: label,
      excludeFromSemantics: true,
      child: Semantics(
        button: onTap != null,
        label: label,
        excludeSemantics: true,
        onTap: onTap,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: CustomPaint(
              painter: GlassSurfacePainter(
                tokens: t,
                radius: BorderRadius.circular(AppRadius.pill),
                fill: t.glassFill,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 34, minWidth: 64),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 16, color: t.voltText),
                      const SizedBox(width: 5),
                      Text(value,
                          style: AppText.label.copyWith(
                              color: t.ink, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded progress bar that grows to its new value.
class AppProgressBar extends StatelessWidget {
  final double value;
  final double height;
  final String semanticsLabel;

  const AppProgressBar({
    super.key,
    required this.value,
    required this.semanticsLabel,
    this.height = 10,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      label: semanticsLabel,
      value: '${(value * 100).round()}%',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: value.clamp(0.0, 1.0)),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => Container(
          height: height,
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
              color: t.surface3,
              borderRadius: BorderRadius.circular(AppRadius.pill)),
          child: FractionallySizedBox(
            widthFactor: value,
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                  color: t.volt,
                  borderRadius: BorderRadius.circular(AppRadius.pill)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Title at the top of a tab, with its actions on the right.
class ScreenTitle extends StatelessWidget {
  /// Titles are large already; past this they would break inside words.
  static const maxTextScale = 1.4;

  final String title;
  final List<Widget> actions;

  const ScreenTitle(this.title, {super.key, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(children: [
        Expanded(
          child: Semantics(
              header: true,
              child: MediaQuery.withClampedTextScaling(
                  maxScaleFactor: maxTextScale,
                  child: Text(title, style: AppText.title))),
        ),
        for (final action in actions) ...[const SizedBox(width: 8), action],
      ]),
    );
  }
}

/// Heading of a block inside a screen, with an optional [trailing] action.
class SectionHeading extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const SectionHeading(this.title, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(children: [
        Expanded(
          child: Semantics(
              header: true, child: Text(title, style: AppText.heading)),
        ),
        if (trailing != null) trailing,
      ]),
    );
  }
}

/// Small capitals above a group of rows.
class GroupLabel extends StatelessWidget {
  final String text;

  const GroupLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Semantics(
        header: true,
        label: text,
        excludeSemantics: true,
        child: Text(text.toUpperCase(),
            style: AppText.overline.copyWith(color: context.tokens.inkMuted)),
      ),
    );
  }
}
