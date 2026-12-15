import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/editor/domain/compile_error_details.dart';
import 'package:luminthor/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:luminthor/features/editor/presentation/widgets/console_panel.dart';
import 'package:luminthor/features/editor/presentation/widgets/editor_chrome.dart';
import 'package:luminthor/features/editor/presentation/widgets/lumi_code_controller.dart';
import 'package:luminthor/features/editor/presentation/widgets/lumi_code_editor.dart';
import 'package:luminthor/features/settings/presentation/viewmodels/settings_view_model.dart';
import 'package:luminthor/src/rust/errors.dart';

/// The code, with the console floating over its end.
class EditorTab extends ConsumerWidget {
  final LumiCodeController codeController;
  final FocusNode focusNode;
  final bool keyboardVisible;

  const EditorTab({
    super.key,
    required this.codeController,
    required this.focusNode,
    required this.keyboardVisible,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    // Watch only what this tab renders: typing changes the source on every
    // keystroke, and the controller already holds the text.
    final highlightedLine =
        ref.watch(editorProvider.select((s) => s.currentStep?.line));
    final isDebugging = ref.watch(editorProvider.select((s) => s.isDebugging));
    final errors =
        ref.watch(editorProvider.select((s) => s.compileResult?.errors));
    final awaitingInput =
        ref.watch(editorProvider.select((s) => s.isAwaitingInput));
    final fontSize = ref.watch(settingsProvider.select((s) => s.fontSize));

    return LayoutBuilder(builder: (context, constraints) {
      // Covered by the title bar and by the dock or the shortcuts.
      final covered = MediaQuery.paddingOf(context);
      final visibleHeight = constraints.maxHeight - covered.vertical;
      final compact = visibleHeight < 300;
      // The keyboard hides the console, unless the program is the one asking
      // for text.
      final typingInput =
          keyboardVisible && awaitingInput && !focusNode.hasFocus;
      final inputOnly = typingInput && visibleHeight < 240;
      final consoleHidden = keyboardVisible && !typingInput;
      final margin = compact ? 4.0 : 10.0;
      const gap = EditorWindow.gap;
      return Column(children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(
                top: covered.top + margin,
                bottom: margin + (consoleHidden ? covered.bottom : 0)),
            child: LumiCodeEditor(
              controller: codeController,
              focusNode: focusNode,
              highlightedLine: highlightedLine,
              errorLines: {
                for (final error in errors ?? const <CompileError>[])
                  if (error.location case final span?) span.line,
              },
              style: AppText.code
                  .copyWith(fontSize: fontSize, height: 22 / 14, color: t.ink),
              onChanged: ref.read(editorProvider.notifier).updateSource,
              readOnly: isDebugging,
              // The window cuts whatever goes past it.
              bleed: EdgeInsets.only(
                  top: covered.top + margin, bottom: constraints.maxHeight),
            ),
          ),
        ),
        Offstage(
          offstage: consoleHidden,
          // From the bottom up, so that the console casts its shadow on the
          // edge below it.
          child: Column(verticalDirection: VerticalDirection.up, children: [
            SizedBox(
              height: covered.bottom + gap,
              width: double.infinity,
              // No code in the crack between the console and the dock, nor
              // beside the dock where it is narrower than the window.
              child: constraints.maxWidth > 500
                  ? ColoredBox(color: t.surface)
                  : const Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                          width: double.infinity,
                          height: 24,
                          child: ScrollEdge(Alignment.topCenter)),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: gap),
              child: ConsolePanel(
                showHeader: !inputOnly,
                contentHeight: inputOnly
                    ? math.max(0, visibleHeight - gap)
                    : compact
                        ? (awaitingInput ? 100 : 64)
                        : visibleHeight < 500
                            ? visibleHeight * .4
                            : 200,
              ),
            ),
          ]),
        ),
      ]);
    });
  }
}
