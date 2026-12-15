import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/shared/widgets/liquid_glass.dart';

/// Round button of glass for the tools that float around the content.
///
/// It swells under the finger like a drop. Only the look of the glass is drawn,
/// because nothing scrolls behind something this small.
class GlassIconButton extends StatefulWidget {
  static const double size = 44;

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const GlassIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  State<GlassIconButton> createState() => _GlassIconButtonState();
}

class _GlassIconButtonState extends State<GlassIconButton> {
  static const _radius = BorderRadius.all(Radius.circular(AppRadius.pill));

  bool _pressed = false;

  void _setPressed(bool pressed) {
    if (pressed != _pressed) setState(() => _pressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final pressed = _pressed && widget.onPressed != null;
    final still = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: pressed && !still ? 1.14 : 1,
        duration: Duration(milliseconds: pressed ? 120 : 320),
        curve: pressed ? Curves.easeOut : Curves.easeOutBack,
        child: CustomPaint(
          painter: GlassShadowPainter(radius: _radius, color: t.glassShadow),
          child: CustomPaint(
            painter: GlassSurfacePainter(
                tokens: t,
                radius: _radius,
                fill: pressed ? t.surface3 : t.surface),
            child: SizedBox.square(
              dimension: GlassIconButton.size,
              child: IconButton(
                tooltip: widget.tooltip,
                onPressed: widget.onPressed,
                style: IconButton.styleFrom(
                  foregroundColor: t.ink,
                  disabledForegroundColor: t.inkMuted.withValues(alpha: .5),
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: Icon(widget.icon, size: 20),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
