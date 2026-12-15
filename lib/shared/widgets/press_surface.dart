import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_tokens.dart';

/// Solid surface raised by a step that disappears when it is pressed.
///
/// The step takes [depth] pixels under [child], so neighbours never move.
class PressSurface extends StatefulWidget {
  final Widget child;

  /// Null disables the surface and flattens it.
  final VoidCallback? onTap;
  final Color color;
  final Color stepColor;
  final OutlinedBorder shape;
  final double depth;

  /// Extra rings drawn around the surface, such as the current lesson's halo.
  final List<BoxShadow> halo;

  /// Announces the surface as one of several options.
  final bool? selected;

  const PressSurface({
    super.key,
    required this.child,
    required this.onTap,
    required this.color,
    required this.stepColor,
    this.shape = const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.md))),
    this.depth = AppPress.depth,
    this.halo = const [],
    this.selected,
  });

  @override
  State<PressSurface> createState() => _PressSurfaceState();
}

class _PressSurfaceState extends State<PressSurface> {
  bool _pressed = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final pressed = _pressed && enabled;
    final step = pressed || !enabled ? 0.0 : widget.depth;
    return Padding(
      padding: EdgeInsets.only(bottom: widget.depth),
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: widget.selected,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppPress.duration,
          transform:
              Matrix4.translationValues(0, pressed ? widget.depth : 0, 0),
          decoration: ShapeDecoration(
            color: widget.color,
            shape: widget.shape,
            shadows: [
              ...widget.halo,
              BoxShadow(color: widget.stepColor, offset: Offset(0, step)),
            ],
          ),
          foregroundDecoration: _focused
              ? ShapeDecoration(
                  shape: widget.shape.copyWith(
                      // Two pixels away from the edge, so it also shows around
                      // surfaces that share the focus colour.
                      side: BorderSide(
                          color: context.tokens.focus,
                          width: 2,
                          strokeAlign: 3)))
              : null,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: widget.onTap,
              customBorder: widget.shape,
              highlightColor: Colors.transparent,
              hoverColor: Colors.transparent,
              focusColor: Colors.transparent,
              onHighlightChanged: (value) => setState(() => _pressed = value),
              onFocusChange: _onFocusChange,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }

  /// The ring only helps keyboard and switch users; a tap also moves focus.
  void _onFocusChange(bool focused) {
    final keyboard =
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    setState(() => _focused = focused && keyboard);
  }
}
