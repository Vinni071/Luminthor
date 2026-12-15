import 'package:flutter/material.dart';
import 'package:luminthor/app/theme/app_tokens.dart';
import 'package:luminthor/app/theme/app_typography.dart';

// Groups, in order: comment, string, keyword, number, called function.
// The order matters: `if (` must be read as a keyword, not as a call.
final _lumiToken = RegExp(r'(//.*|/\*[\s\S]*?\*/)'
    r'|("[^"\\]*(?:\\.[^"\\]*)*")'
    r'|(\b(?:var|const|if|else|while|for|fn|return|true|false|null|and|or|not|in|break|continue)\b)'
    r'|(\b\d+(?:\.\d+)?\b)'
    r'|(\b(?:print|read)\b|\b[A-Za-z_]\w*(?=\s*\())');

/// Splits [source] into coloured spans, one per Lumi token.
TextSpan highlightLumi(String source, AppTokens tokens, {TextStyle? style}) {
  final spans = <TextSpan>[];
  var end = 0;
  void plain(int until) {
    if (until > end) {
      spans.add(TextSpan(text: source.substring(end, until), style: style));
    }
  }

  for (final match in _lumiToken.allMatches(source)) {
    plain(match.start);
    spans.add(TextSpan(
      text: match[0],
      style: match[1] != null
          ? TextStyle(color: tokens.synComment, fontStyle: FontStyle.italic)
          : match[2] != null
              ? TextStyle(color: tokens.synString)
              : match[3] != null
                  ? TextStyle(
                      color: tokens.synKeyword, fontWeight: FontWeight.w500)
                  : match[4] != null
                      ? TextStyle(color: tokens.synNumber)
                      : TextStyle(color: tokens.synFunction),
    ));
    end = match.end;
  }
  plain(source.length);
  return TextSpan(style: style, children: spans);
}

/// Read-only Lumi code on a solid surface, scrollable sideways.
class LumiCodeView extends StatelessWidget {
  final String code;
  final double fontSize;
  final bool showLineNumbers;

  const LumiCodeView(this.code,
      {super.key, this.fontSize = 14, this.showLineNumbers = false});

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = AppText.code.copyWith(color: t.ink, fontSize: fontSize);
    final text = code.trimRight();
    final lines = '\n'.allMatches(text).length + 1;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (showLineNumbers) ...[
        ExcludeSemantics(
          child: Text([for (var i = 1; i <= lines; i++) '$i'].join('\n'),
              textAlign: TextAlign.right,
              style: style.copyWith(color: t.inkSubtle)),
        ),
        const SizedBox(width: 14),
      ],
      Expanded(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SelectableText.rich(highlightLumi(text, t, style: style)),
        ),
      ),
    ]);
  }
}
