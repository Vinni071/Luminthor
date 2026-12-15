import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/shared/widgets/liquid_glass.dart';

@immutable
class LiquidGlassNavItem {
  final Key? key;
  final IconData icon;
  final String label;

  const LiquidGlassNavItem({this.key, required this.icon, required this.label});
}

/// Floating tab bar made of glass.
///
/// At rest the selected tab wears a solid volt pill. Touching the bar lifts
/// that pill into a drop of clear glass that follows the finger, bends and
/// magnifies the icons under it, and settles back into a pill on the tab where
/// it is released. Tapping a tab sends the drop there.
class LiquidGlassNavBar extends StatefulWidget {
  static const double height = 68;

  final List<LiquidGlassNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// The screen's main action, at the end of the bar. It is not a tab: the drop
  /// never lands on it.
  final Widget? action;
  final double actionWidth;

  const LiquidGlassNavBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    this.action,
    this.actionWidth = 80,
  });

  @override
  State<LiquidGlassNavBar> createState() => _LiquidGlassNavBarState();
}

class _LiquidGlassNavBarState extends State<LiquidGlassNavBar>
    with SingleTickerProviderStateMixin {
  static const _padding = 6.0;
  static const _pill = Size(48, 30);

  /// Room around the action, smaller than the tabs' so that it stands out.
  static const _actionMargin = 4.0;

  /// Distance from the top of a tab to its pill. It leaves the same room above
  /// the pill as below the label.
  static const _pillTop = 5.0;

  /// How far the drop grows past its tab, sideways and up and down.
  static const _overflow = Size(13, 6);

  late final Ticker _ticker = createTicker(_tick);
  Duration _lastTick = Duration.zero;

  /// Centre of the pill, in tabs: 0 is the first one.
  late final _Spring _position = _Spring(widget.selectedIndex.toDouble());

  /// 0 is the resting pill, 1 is the drop of glass.
  final _Spring _lift = _Spring(0, stiffness: 340, damping: 25);

  bool _holding = false;
  double _itemWidth = 1;

  int get _lastIndex => widget.items.length - 1;

  @override
  void didUpdateWidget(LiquidGlassNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex && !_holding) {
      _travelTo(widget.selectedIndex);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  bool get _reducedMotion => MediaQuery.disableAnimationsOf(context);

  void _travelTo(int index) {
    _position
      ..target = index.toDouble()
      ..stiffness = 260
      ..damping = 25;
    _wake();
  }

  void _wake() {
    if (_reducedMotion) {
      setState(() {
        _position.jump(_position.target.roundToDouble());
        _lift.jump(0);
      });
    } else if (!_ticker.isActive) {
      _lastTick = Duration.zero;
      _ticker.start();
    }
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;
    setState(() {
      _position.advance(dt);
      // The drop stays up until it is almost over its tab.
      _lift
        ..target = _holding || _position.distance > .3 ? 1 : 0
        ..advance(dt);
    });
    if (!_holding && _position.settled && _lift.settled) _ticker.stop();
  }

  double _tabAt(Offset local) => (local.dx - _padding) / _itemWidth - .5;

  void _hold(Offset local) {
    _holding = true;
    _follow(local);
  }

  void _follow(Offset local) {
    final before = _position.target.round();
    _position
      ..target = _tabAt(local).clamp(-.15, _lastIndex + .15)
      ..stiffness = 620
      ..damping = 42;
    if (_position.target.round() != before) HapticFeedback.selectionClick();
    _wake();
  }

  void _release() {
    if (!_holding) return;
    _holding = false;
    final index = _position.target.round().clamp(0, _lastIndex);
    _travelTo(index);
    if (index != widget.selectedIndex) widget.onSelected(index);
  }

  void _cancel() {
    if (!_holding) return;
    _holding = false;
    _travelTo(widget.selectedIndex);
  }

  void _tap(TapUpDetails details) {
    final index = _tabAt(details.localPosition).round().clamp(0, _lastIndex);
    if (index != widget.selectedIndex) widget.onSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: SizedBox(
        height: LiquidGlassNavBar.height,
        child: LayoutBuilder(builder: (context, constraints) {
          final action =
              widget.action == null ? 0.0 : widget.actionWidth + _actionMargin;
          _itemWidth = (constraints.maxWidth - 2 * _padding - action) /
              widget.items.length;
          return _buildBar(context, action);
        }),
      ),
    );
  }

  Widget _buildBar(BuildContext context, double actionExtent) {
    final t = context.tokens;
    final lift = _lift.value.clamp(0.0, 1.0);
    // Overshoot on purpose: the drop wobbles as it grows and shrinks.
    final growth = math.max(0.0, _lift.value);
    final center = Offset(
        _padding + (_position.value + .5) * _itemWidth,
        lerpDouble(_padding + _pillTop + _pill.height / 2,
            LiquidGlassNavBar.height / 2, lift)!);
    final speed = math.min(_position.velocity.abs() / 12, 1.0) * lift;
    final size = Size(
      lerpDouble(math.min(_pill.width, _itemWidth),
              _itemWidth + 2 * _overflow.width, growth)! *
          (1 + .22 * speed),
      lerpDouble(_pill.height, LiquidGlassNavBar.height + 2 * _overflow.height,
              growth)! *
          (1 - .12 * speed),
    );
    final drop =
        Rect.fromCenter(center: center, width: size.width, height: size.height);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: _gestures(
            LiquidGlass(
              child: Stack(children: [
                Positioned.fromRect(
                  rect: drop,
                  child: DecoratedBox(
                    decoration: ShapeDecoration(
                        color: t.volt.withValues(alpha: 1 - lift),
                        shape: const StadiumBorder()),
                  ),
                ),
                Positioned.fill(
                  left: _padding,
                  top: _padding,
                  right: _padding + actionExtent,
                  bottom: _padding,
                  child: Row(children: [
                    for (var i = 0; i < widget.items.length; i++)
                      Expanded(
                        child: _NavTab(
                          key: widget.items[i].key,
                          item: widget.items[i],
                          selected: i == widget.selectedIndex,
                          proximity: (1 - (_position.value - i).abs() * 1.5)
                              .clamp(0.0, 1.0),
                          lift: lift,
                          onActivate: () => widget.onSelected(i),
                        ),
                      ),
                  ]),
                ),
              ]),
            ),
          ),
        ),
        // Above the gestures, so pressing it never lifts the drop, and under
        // the drop, which bends it when it passes by.
        if (widget.action case final action?)
          Positioned(
            top: _actionMargin,
            right: _actionMargin,
            bottom: _actionMargin,
            width: widget.actionWidth,
            child: action,
          ),
        if (lift > .01)
          Positioned.fromRect(
            rect: drop,
            child: IgnorePointer(
              child: LiquidGlass(
                lens: GlassLens.loupe,
                fill: t.glassTintVolt.withValues(alpha: .1),
                strength: lift,
              ),
            ),
          ),
      ],
    );
  }

  Widget _gestures(Widget child) => RawGestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        gestures: {
          TapGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
            TapGestureRecognizer.new,
            (recognizer) => recognizer.onTapUp = _tap,
          ),
          HorizontalDragGestureRecognizer: GestureRecognizerFactoryWithHandlers<
              HorizontalDragGestureRecognizer>(
            HorizontalDragGestureRecognizer.new,
            (recognizer) => recognizer
              ..onStart = ((details) => _hold(details.localPosition))
              ..onUpdate = ((details) => _follow(details.localPosition))
              ..onEnd = ((_) => _release())
              ..onCancel = _cancel,
          ),
          // Resting a finger on the bar is enough to lift the drop.
          LongPressGestureRecognizer:
              GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
            () => LongPressGestureRecognizer(
                duration: const Duration(milliseconds: 160)),
            (recognizer) => recognizer
              ..onLongPressStart = ((details) => _hold(details.localPosition))
              ..onLongPressMoveUpdate =
                  ((details) => _follow(details.localPosition))
              ..onLongPressEnd = ((_) => _release())
              ..onLongPressCancel = _cancel,
          ),
        },
        child: child,
      );
}

class _NavTab extends StatefulWidget {
  final LiquidGlassNavItem item;
  final bool selected;

  /// 1 when the pill is centred on this tab, 0 when it is away.
  final double proximity;
  final double lift;
  final VoidCallback onActivate;

  const _NavTab({
    super.key,
    required this.item,
    required this.selected,
    required this.proximity,
    required this.lift,
    required this.onActivate,
  });

  @override
  State<_NavTab> createState() => _NavTabState();
}

class _NavTabState extends State<_NavTab> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Dark on the solid pill, volt under the clear glass.
    final active = Color.lerp(t.onVolt, t.voltText, widget.lift)!;
    return Semantics(
      button: true,
      selected: widget.selected,
      label: widget.item.label,
      excludeSemantics: true,
      onTap: widget.onActivate,
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) => widget.onActivate()),
        },
        child: DecoratedBox(
          decoration: ShapeDecoration(
            shape: StadiumBorder(
                side: _focused
                    ? BorderSide(color: t.focus, width: 2)
                    : BorderSide.none),
          ),
          child: Column(
            children: [
              const SizedBox(height: _LiquidGlassNavBarState._pillTop),
              SizedBox(
                height: _LiquidGlassNavBarState._pill.height,
                child: Icon(widget.item.icon,
                    size: 20,
                    color: Color.lerp(t.inkMuted, active, widget.proximity)),
              ),
              const SizedBox(height: 2),
              SizedBox(
                height: 16,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Text(
                      widget.item.label,
                      maxLines: 1,
                      style: AppText.caption.copyWith(
                        color: t.ink,
                        fontSize: 11,
                        height: 14 / 11,
                        fontWeight: widget.proximity > .5
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Damped spring whose target can move at any time.
class _Spring {
  static const _step = 1 / 240;

  double value;
  double velocity = 0;
  double target;
  double stiffness;
  double damping;

  _Spring(this.value, {this.stiffness = 260, this.damping = 25})
      : target = value;

  double get distance => (target - value).abs();

  bool get settled => distance < .002 && velocity.abs() < .01;

  void jump(double to) {
    value = target = to;
    velocity = 0;
  }

  void advance(double dt) {
    // Small fixed steps keep it stable whatever the frame rate.
    var remaining = math.min(dt, 1.0);
    while (remaining > 0) {
      final step = math.min(remaining, _step);
      velocity += (stiffness * (target - value) - damping * velocity) * step;
      value += velocity * step;
      remaining -= step;
    }
    if (settled) jump(target);
  }
}
