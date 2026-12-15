import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/shared/widgets/lumi_code_view.dart';

class LumiCodeController extends TextEditingController {
  LumiCodeController({super.text});

  void insertText(String insertion, {String suffix = ''}) {
    final current = value;
    final selection = current.selection;
    final hasSelection =
        selection.isValid && selection.end <= current.text.length;
    final start = hasSelection ? selection.start : current.text.length;
    final end = hasSelection ? selection.end : current.text.length;
    // Paired shortcuts wrap selected text. Other shortcuts replace it, just as
    // typing on the keyboard would.
    final selectedText =
        suffix.isEmpty ? '' : current.text.substring(start, end);
    final replacement = '$insertion$selectedText$suffix';

    value = TextEditingValue(
      text: current.text.replaceRange(start, end, replacement),
      selection: TextSelection.collapsed(
        offset: start + insertion.length + selectedText.length,
      ),
    );
  }

  /// Replaces the text from [start] up to the cursor, leaving the cursor
  /// between [text] and [suffix].
  void replaceBeforeCursor(int start, String text, {String suffix = ''}) {
    final current = value;
    value = TextEditingValue(
      text: current.text
          .replaceRange(start, current.selection.end, '$text$suffix'),
      selection: TextSelection.collapsed(offset: start + text.length),
    );
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) =>
      highlightLumi(text, context.tokens, style: style);
}
