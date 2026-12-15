import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/editor/domain/lumi_keyboard_shortcuts.dart';
import 'package:luminthor/shared/widgets/liquid_glass.dart';

/// Glass bar with symbols and keywords that are hard to reach on a phone
/// keyboard.
class LumiKeyboardToolbar extends StatelessWidget {
  final ValueChanged<LumiKeyboardShortcut> onInsert;
  final VoidCallback onDismiss;

  /// Runs the code, since the keyboard covers the dock. Null while it runs.
  final VoidCallback? onExecute;
  final bool compact;

  const LumiKeyboardToolbar({
    super.key,
    required this.onInsert,
    required this.onDismiss,
    required this.onExecute,
    this.compact = false,
  });

  static double heightFor({required bool compact}) => compact ? 48 : 56;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    // Keep taps and scrolling inside the editor's input region so the keyboard
    // and selection stay active while using shortcuts.
    return TextFieldTapRegion(
      child: ExcludeFocus(
        child: LiquidGlass(
          child: SizedBox(
            height: heightFor(compact: compact),
            child: Row(children: [
              Expanded(
                // The keys dissolve before the divider instead of being cut.
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Colors.black, Colors.black, Colors.transparent],
                    stops: [0, .92, 1],
                  ).createShader(bounds),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(left: 12, right: 20),
                    child: Row(children: [
                      for (final shortcut in lumiKeyboardShortcuts)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: _Key(
                              shortcut: shortcut,
                              onTap: () => onInsert(shortcut)),
                        ),
                    ]),
                  ),
                ),
              ),
              SizedBox(height: 24, child: VerticalDivider(color: t.lineStrong)),
              IconButton(
                tooltip: 'Recolher teclado',
                onPressed: onDismiss,
                icon: const Icon(AppIcons.keyboardOff),
              ),
              IconButton(
                tooltip: 'Executar',
                onPressed: onExecute,
                style: IconButton.styleFrom(
                  backgroundColor: t.volt,
                  foregroundColor: t.onVolt,
                  disabledBackgroundColor: t.voltSoft,
                  disabledForegroundColor: t.inkMuted,
                  // Draws at 40px, concentric with the bar, and still answers
                  // to 44px of touch.
                  minimumSize: const Size.square(40),
                  fixedSize: const Size.square(40),
                  shape: const CircleBorder(),
                  tapTargetSize: MaterialTapTargetSize.padded,
                ),
                icon: const Icon(AppIcons.playFilled, size: 18),
              ),
              SizedBox(width: compact ? 2 : 6),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Key extends StatelessWidget {
  final LumiKeyboardShortcut shortcut;
  final VoidCallback onTap;

  const _Key({required this.shortcut, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return TextButton(
      key: ValueKey('lumi-shortcut-${shortcut.label}'),
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: t.ink,
        backgroundColor: t.ink.withValues(alpha: .07),
        // The button draws at 38px and still answers to 44px of touch.
        minimumSize: const Size(40, 38),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm)),
        textStyle: AppText.code.copyWith(fontWeight: FontWeight.w500),
      ),
      child: Tooltip(message: shortcut.tooltip, child: Text(shortcut.label)),
    );
  }
}
