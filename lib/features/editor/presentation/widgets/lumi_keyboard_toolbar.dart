import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_icons.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/editor/domain/lumi_keyboard_shortcuts.dart';

/// Symbols and keywords that are hard to reach on a phone keyboard.
class LumiKeyboardToolbar extends StatelessWidget {
  final ValueChanged<LumiKeyboardShortcut> onInsert;
  final VoidCallback onDismiss;
  final bool compact;

  const LumiKeyboardToolbar({
    super.key,
    required this.onInsert,
    required this.onDismiss,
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
        child: Container(
          height: heightFor(compact: compact),
          decoration: BoxDecoration(
              color: t.surface2,
              border: Border(top: BorderSide(color: t.line))),
          child: Material(
            type: MaterialType.transparency,
            child: Row(children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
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
              SizedBox(height: 24, child: VerticalDivider(color: t.lineStrong)),
              IconButton(
                tooltip: 'Recolher teclado',
                onPressed: onDismiss,
                icon: const Icon(AppIcons.keyboardOff),
              ),
              const SizedBox(width: 4),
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
        backgroundColor: t.surface,
        // The button draws at 38px and still answers to 44px of touch.
        minimumSize: const Size(40, 38),
        tapTargetSize: MaterialTapTargetSize.padded,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        side: BorderSide(color: t.line),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm)),
        textStyle: AppText.code.copyWith(fontWeight: FontWeight.w500),
      ),
      child: Tooltip(message: shortcut.tooltip, child: Text(shortcut.label)),
    );
  }
}
