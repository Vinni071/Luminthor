import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';
import 'package:luminthor/features/editor/domain/compile_error_details.dart';
import 'package:luminthor/features/editor/presentation/viewmodels/editor_view_model.dart';
import 'package:luminthor/features/editor/presentation/widgets/console_panel.dart';
import 'package:luminthor/features/editor/presentation/widgets/lumi_code_controller.dart';
import 'package:luminthor/features/editor/presentation/widgets/lumi_code_editor.dart';
import 'package:luminthor/features/settings/presentation/viewmodels/settings_view_model.dart';
import 'package:luminthor/src/rust/errors.dart';

/// The code, with the console under it.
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

    return Container(
      decoration: BoxDecoration(color: t.surface),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < 300;
          // The keyboard hides the console, unless the program is the one
          // asking for text.
          final typingInput =
              keyboardVisible && awaitingInput && !focusNode.hasFocus;
          final inputOnly = typingInput && constraints.maxHeight < 240;
          return Column(
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: compact ? 4 : 10),
                  child: LumiCodeEditor(
                    controller: codeController,
                    focusNode: focusNode,
                    highlightedLine: highlightedLine,
                    errorLines: {
                      for (final error in errors ?? const <CompileError>[])
                        if (error.location case final span?) span.line,
                    },
                    style: AppText.code.copyWith(
                        fontSize: fontSize, height: 22 / 14, color: t.ink),
                    onChanged: ref.read(editorProvider.notifier).updateSource,
                    readOnly: isDebugging,
                  ),
                ),
              ),
              Offstage(
                offstage: keyboardVisible && !typingInput,
                child: ConsolePanel(
                  showHeader: !inputOnly,
                  contentHeight: inputOnly
                      ? constraints.maxHeight
                      : compact
                          ? (awaitingInput ? 100 : 64)
                          : constraints.maxHeight < 500
                              ? constraints.maxHeight * .4
                              : 200,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
