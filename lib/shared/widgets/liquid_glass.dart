import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/core/errors/error_reporter.dart';

/// Optical settings of a [LiquidGlass] surface, in logical pixels.
@immutable
class GlassLens {
  /// Width of the bevelled rim where light bends.
  final double edge;

  /// Displacement at the rim. Positive values pull the outside in.
  final double bend;

  /// Magnification of the flat centre.
  final double zoom;

  /// Relative difference between how much red and blue bend.
  final double chroma;
  final double blur;
  final double saturation;

  const GlassLens({
    this.edge = 18,
    this.bend = 20,
    this.zoom = 1,
    this.chroma = .12,
    this.blur = 3.5,
    this.saturation = 1.5,
  });

  /// Bars and headers: frosted enough to keep their labels readable.
  static const bar = GlassLens();

  /// Sheets with text to read: what is behind turns into soft shapes.
  static const panel = GlassLens(edge: 22, bend: 24, blur: 8, saturation: 1.4);

  /// The lens dragged over the navigation bar: clear, so the icons under it
  /// stay sharp while they are magnified.
  static const loupe = GlassLens(
      edge: 20, bend: 13, zoom: 1.16, chroma: .16, blur: .4, saturation: 1.1);

  /// The same glass at [strength] 0 (invisible) to 1.
  GlassLens scaled(double strength) => strength == 1
      ? this
      : GlassLens(
          edge: edge,
          bend: bend * strength,
          zoom: 1 + (zoom - 1) * strength,
          chroma: chroma,
          blur: blur * strength,
          saturation: 1 + (saturation - 1) * strength,
        );
}

/// Translucent surface for elements that float over scrolling content.
///
/// On Impeller the backdrop is refracted by `shaders/liquid_glass.frag`; other
/// renderers fall back to a blur. Never stack glass on glass, and never use it
/// where nothing scrolls underneath: it would just look like a grey card.
class LiquidGlass extends StatelessWidget {
  final Widget? child;
  final BorderRadius borderRadius;
  final GlassLens lens;

  /// Defaults to the theme's glass fill.
  final Color? fill;
  final bool shadow;

  /// Fades the whole material, optics included. Wrapping the glass in an
  /// [Opacity] would isolate it from the backdrop it needs to sample.
  final double strength;

  const LiquidGlass({
    super.key,
    this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(AppRadius.pill)),
    this.lens = GlassLens.bar,
    this.fill,
    this.shadow = true,
    this.strength = 1,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return CustomPaint(
      painter: shadow
          ? GlassShadowPainter(
              radius: borderRadius,
              color:
                  t.glassShadow.withValues(alpha: t.glassShadow.a * strength))
          : null,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: _Backdrop(
          lens: lens.scaled(strength),
          borderRadius: borderRadius,
          child: CustomPaint(
            painter: GlassSurfacePainter(
                tokens: t,
                radius: borderRadius,
                fill: fill ?? t.glassFill,
                strength: strength),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Loads the lens once and tells every glass surface when it is ready.
class _LensProgram extends ChangeNotifier {
  static final instance = _LensProgram._();

  _LensProgram._() {
    if (ui.ImageFilter.isShaderFilterSupported) _load();
  }

  ui.FragmentProgram? program;

  Future<void> _load() async {
    try {
      program = await ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag');
      notifyListeners();
    } catch (error, stack) {
      // The blur fallback stays in place.
      reportError('Não foi possível carregar a lente de vidro', error, stack);
    }
  }
}

class _Backdrop extends StatelessWidget {
  final GlassLens lens;
  final BorderRadius borderRadius;
  final Widget child;

  const _Backdrop({
    required this.lens,
    required this.borderRadius,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final route = ModalRoute.of(context);
    // Scrolling moves whole layers without repainting them, but the lens has
    // to know where on the screen it is.
    final scrolls = <Listenable>[];
    var scrollable = Scrollable.maybeOf(context);
    while (scrollable != null) {
      scrolls.add(scrollable.position);
      scrollable = Scrollable.maybeOf(scrollable.context);
    }
    final motion = scrolls.isEmpty ? null : Listenable.merge(scrolls);
    return ListenableBuilder(
      listenable: Listenable.merge([
        _LensProgram.instance,
        route?.animation,
        route?.secondaryAnimation,
      ]),
      builder: (context, child) {
        // While a page transition paints the route into its own layer the
        // backdrop no longer lines up with the screen, so use the plain blur.
        final settled = (route?.animation?.isCompleted ?? true) &&
            (route?.secondaryAnimation?.isDismissed ?? true);
        return _GlassBackdrop(
          program: settled ? _LensProgram.instance.program : null,
          lens: lens,
          borderRadius: borderRadius,
          devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
          motion: motion,
          child: child,
        );
      },
      child: child,
    );
  }
}

class _GlassBackdrop extends SingleChildRenderObjectWidget {
  final ui.FragmentProgram? program;
  final GlassLens lens;
  final BorderRadius borderRadius;
  final double devicePixelRatio;
  final Listenable? motion;

  const _GlassBackdrop({
    required this.program,
    required this.lens,
    required this.borderRadius,
    required this.devicePixelRatio,
    required this.motion,
    super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderGlassBackdrop(program, lens, borderRadius, devicePixelRatio)
        ..motion = motion;

  @override
  void updateRenderObject(
      BuildContext context, covariant RenderObject renderObject) {
    (renderObject as _RenderGlassBackdrop)
      ..update(program, lens, borderRadius, devicePixelRatio)
      ..motion = motion;
  }
}

class _RenderGlassBackdrop extends RenderProxyBox {
  _RenderGlassBackdrop(
      this._program, this._lens, this._radius, this._devicePixelRatio);

  ui.FragmentProgram? _program;
  ui.FragmentShader? _shader;
  GlassLens _lens;
  BorderRadius _radius;
  double _devicePixelRatio;
  Listenable? _motion;

  /// Notifies when the glass moves on the screen without being laid out again.
  set motion(Listenable? value) {
    if (value == _motion) return;
    if (attached) _motion?.removeListener(markNeedsPaint);
    _motion = value;
    if (attached) _motion?.addListener(markNeedsPaint);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _motion?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _motion?.removeListener(markNeedsPaint);
    super.detach();
  }

  void update(ui.FragmentProgram? program, GlassLens lens, BorderRadius radius,
      double devicePixelRatio) {
    if (program == _program &&
        lens == _lens &&
        radius == _radius &&
        devicePixelRatio == _devicePixelRatio) {
      return;
    }
    if (program != _program) {
      _shader?.dispose();
      _shader = null;
    }
    _program = program;
    _lens = lens;
    _radius = radius;
    _devicePixelRatio = devicePixelRatio;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  /// CSS-style saturation as a colour matrix.
  static ui.ColorFilter _saturate(double s) {
    const r = .2126, g = .7152, b = .0722;
    final i = 1 - s;
    return ui.ColorFilter.matrix([
      r * i + s, g * i, b * i, 0, 0, //
      r * i, g * i + s, b * i, 0, 0, //
      r * i, g * i, b * i + s, 0, 0, //
      0, 0, 0, 1, 0, //
    ]);
  }

  ui.ImageFilter _filter() {
    final program = _program;
    if (program == null) {
      if (_lens.zoom == 1) {
        return ui.ImageFilter.compose(
          outer: _saturate(_lens.saturation),
          inner: ui.ImageFilter.blur(
              sigmaX: 8, sigmaY: 8, tileMode: TileMode.mirror),
        );
      }
      // No refraction without the shader, but the centre is still magnified.
      final center = localToGlobal(size.center(Offset.zero));
      final matrix = Matrix4.translationValues(center.dx, center.dy, 0)
        ..scaleByDouble(_lens.zoom, _lens.zoom, 1, 1)
        ..translateByDouble(-center.dx, -center.dy, 0, 1);
      return ui.ImageFilter.matrix(matrix.storage,
          filterQuality: FilterQuality.high);
    }
    final scale = _devicePixelRatio;
    // A square top edge (headers) is a rounded box that starts off screen.
    final corner = _radius.bottomLeft.y;
    final overshoot = _radius.topLeft.y < corner ? corner + _lens.edge : 0.0;
    final rect = Rect.fromPoints(
      localToGlobal(Offset(0, -overshoot)),
      localToGlobal(size.bottomRight(Offset.zero)),
    );
    final shader = _shader ??= program.fragmentShader();
    final values = [
      rect.left * scale,
      rect.top * scale,
      rect.width * scale,
      rect.height * scale,
      math.min(corner, rect.shortestSide / 2) * scale,
      math.min(_lens.edge, rect.shortestSide / 2) * scale,
      _lens.bend * scale,
      _lens.zoom,
      _lens.chroma,
      _lens.blur * scale,
      _lens.saturation,
    ];
    // Floats 0 and 1 hold the backdrop size, which the engine fills in.
    for (var i = 0; i < values.length; i++) {
      shader.setFloat(i + 2, values[i]);
    }
    return ui.ImageFilter.shader(shader);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null) {
      layer = null;
      return;
    }
    final backdrop = (layer as BackdropFilterLayer?) ?? BackdropFilterLayer();
    backdrop.filter = _filter();
    layer = backdrop;
    context.pushLayer(backdrop, super.paint, offset);
  }
}

/// Fill, rim, top-left highlight and inner glow of the glass.
///
/// Also used alone, without a backdrop, by small pills and keys that must read
/// as the same material but have nothing to refract.
class GlassSurfacePainter extends CustomPainter {
  final AppTokens tokens;
  final BorderRadius radius;
  final Color fill;
  final double strength;

  const GlassSurfacePainter({
    required this.tokens,
    required this.radius,
    required this.fill,
    this.strength = 1,
  });

  Color _fade(Color color, [double factor = 1]) =>
      color.withValues(alpha: color.a * strength * factor);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = radius.toRRect(rect).scaleRadii();
    canvas.drawRRect(shape, Paint()..color = _fade(fill));

    canvas.save();
    canvas.clipRRect(shape);
    canvas.drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..color = _fade(tokens.glassGlow)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    canvas.restore();

    canvas.drawRRect(
        shape.deflate(.5),
        Paint()
          ..style = PaintingStyle.stroke
          ..color = _fade(tokens.glassRing));
    canvas.drawRRect(
        shape.deflate(.75),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _fade(tokens.glassHighlight),
              _fade(tokens.glassHighlight, 0),
              _fade(tokens.glassHighlight, 0),
              _fade(tokens.glassHighlight, .35),
            ],
            stops: const [0, .42, .7, 1],
          ).createShader(rect));
  }

  @override
  bool shouldRepaint(covariant GlassSurfacePainter oldDelegate) =>
      oldDelegate.tokens != tokens ||
      oldDelegate.radius != radius ||
      oldDelegate.fill != fill ||
      oldDelegate.strength != strength;
}

/// Soft drop shadow that, like a CSS box shadow, is not visible through the
/// translucent surface itself.
class GlassShadowPainter extends CustomPainter {
  final BorderRadius radius;
  final Color color;

  const GlassShadowPainter({required this.radius, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final shape = radius.toRRect(rect).scaleRadii();
    canvas.save();
    canvas.clipPath(Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(rect.inflate(60))
      ..addRRect(shape));
    canvas.drawRRect(
        shape.shift(const Offset(0, 8)),
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant GlassShadowPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.color != color;
}
